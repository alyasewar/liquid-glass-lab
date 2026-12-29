import SwiftUI

/// The drops of glass and how they move. They have weight: they lag behind the hand, stretch as they go, and glide when let go.
@Observable @MainActor final class Drops {
    struct Drop { var at: CGPoint, half: CGSize, speed = CGVector.zero, goal: CGPoint? = nil }
    /// Places are parts of the window, so nothing is lost when it is resized.
    @ObservationIgnored var list: [Drop] = [Drop(at: CGPoint(x: 0.36, y: 0.42), half: CGSize(width: 138, height: 138)), Drop(at: CGPoint(x: 0.53, y: 0.36), half: CGSize(width: 74, height: 74)), Drop(at: CGPoint(x: 0.44, y: 0.74), half: CGSize(width: 190, height: 52))]
    private(set) var moving = false
    @ObservationIgnored private var last = Date.distantPast
    @ObservationIgnored private var held: Int?
    @ObservationIgnored private var from: CGPoint?
    @ObservationIgnored private var base = CGPoint.zero

    func grab(_ p: CGPoint, in size: CGSize) {
        held = list.indices.filter { i in let d = list[i]; return abs(p.x - d.at.x * size.width) < d.half.width + 12 && abs(p.y - d.at.y * size.height) < d.half.height + 12 }
            .min { a, b in away(a, p, size) < away(b, p, size) }
    }
    private func away(_ i: Int, _ p: CGPoint, _ s: CGSize) -> Double { hypot(p.x - list[i].at.x * s.width, p.y - list[i].at.y * s.height) }

    func pull(from start: CGPoint, by move: CGSize, in size: CGSize) {
        if start != from { from = start; grab(start, in: size); if let h = held { base = list[h].at } }
        guard let h = held else { return }
        list[h].goal = CGPoint(x: base.x + move.width / size.width, y: base.y + move.height / size.height); wake()
    }
    func release() { if let h = held { list[h].goal = nil }; held = nil; from = nil }

    private func wake() { if !moving { moving = true; last = .now } }

    func step(_ now: Date, in size: CGSize) {
        guard moving, size.width > 0 else { return }
        let dt = min(0.032, max(0, now.timeIntervalSince(last))); last = now; var busy = false
        for i in list.indices {
            var d = list[i], x = d.at.x * size.width, y = d.at.y * size.height
            if let g = d.goal {
                let k = 210.0, c = 2 * k.squareRoot() * 0.72
                d.speed.dx += (k * (g.x * size.width - x) - c * d.speed.dx) * dt; d.speed.dy += (k * (g.y * size.height - y) - c * d.speed.dy) * dt
            } else { let f = exp(-3.2 * dt); d.speed.dx *= f; d.speed.dy *= f }
            x += d.speed.dx * dt; y += d.speed.dy * dt
            // The window has walls.
            let w = min(d.half.width, size.width / 2), h = min(d.half.height, size.height / 2)
            if x < w { x = w; d.speed.dx = abs(d.speed.dx) * 0.5 }; if x > size.width - w { x = size.width - w; d.speed.dx = -abs(d.speed.dx) * 0.5 }
            if y < h { y = h; d.speed.dy = abs(d.speed.dy) * 0.5 }; if y > size.height - h { y = size.height - h; d.speed.dy = -abs(d.speed.dy) * 0.5 }
            d.at = CGPoint(x: x / size.width, y: y / size.height); list[i] = d
            if d.goal != nil || hypot(d.speed.dx, d.speed.dy) > 3 { busy = true }
        }
        if moving != busy { moving = busy }
    }

    /// What the shader needs. A moving drop is longer the way it goes, and thinner across.
    func numbers(in size: CGSize) -> [Float] {
        list.flatMap { d -> [Float] in
            let sx = min(0.16, abs(d.speed.dx) / 7000), sy = min(0.16, abs(d.speed.dy) / 7000), w = d.half.width * (1 + sx - sy * 0.6), h = d.half.height * (1 + sy - sx * 0.6)
            return [d.at.x * size.width, d.at.y * size.height, w, h, min(w, h)].map(Float.init)
        }
    }
}

/// Glass made by hand: for every pixel, where does the light that reaches your eye come from?
struct LensLab: View {
    let scene: Scenery
    @State private var drops = Drops()
    @AppStorage("index") private var index = 1.52
    @AppStorage("depth") private var depth = 62.0
    @AppStorage("melt") private var melt = 90.0
    @AppStorage("split") private var split = 0.035
    @AppStorage("frost") private var frost = 0.0

    private struct Matter: Identifiable, Hashable { let name: String, index: Double; var id: String { name } }
    private let matter = [Matter(name: "Water", index: 1.33), Matter(name: "Glass", index: 1.52), Matter(name: "Ruby", index: 1.77), Matter(name: "Diamond", index: 2.42)]

    var body: some View {
        GeometryReader { g in
            GlassView(scene: scene, size: g.size, numbers: GlassNumbers(melt: Float(melt), index: Float(index), depth: Float(depth), split: Float(split), frost: Float(frost)), drops: drops)
            .contentShape(.rect)
            .gesture(DragGesture(minimumDistance: 0).onChanged { drops.pull(from: $0.startLocation, by: $0.translation, in: g.size) }.onEnded { _ in drops.release() })
            .accessibilityElement().accessibilityLabel("Three drops of glass over a picture")
        }
        .overlay(alignment: .topTrailing) {
            VStack(alignment: .leading, spacing: 16) {
                Choice(options: matter, value: Binding { matter.min { abs($0.index - index) < abs($1.index - index) }.flatMap { abs($0.index - index) < 0.015 ? $0 : nil } ?? Matter(name: "", index: 0) } set: { m in withAnimation { index = m.index } }, fill: true) { Text($0.name) }
                    .padding(.horizontal, -8)
                Dial(name: "Refractive index", value: $index, range: 1...2.6, text: index.formatted(.number.precision(.fractionLength(2))))
                Dial(name: "Edge depth", value: $depth, range: 8...180, text: "\(Int(depth)) pt")
                Dial(name: "Pull between drops", value: $melt, range: 0...220, text: "\(Int(melt)) pt")
                Dial(name: "Colour split", value: $split, range: 0...0.2, text: split.formatted(.number.precision(.fractionLength(3))))
                Dial(name: "Frost", value: $frost, range: 0...24, text: "\(Int(frost)) pt")
            }
            .panel()
        }
    }
}
