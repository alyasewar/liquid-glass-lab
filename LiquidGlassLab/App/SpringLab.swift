import SwiftUI

/// Four keycaps to throw. Each goes to the spot nearest to where the throw would have taken it, on a spring you can change.
struct SpringLab: View {
    @AppStorage("duration") private var duration = 0.55
    @AppStorage("bounce") private var bounce = 0.35
    @AppStorage("throw") private var reach = 0.75
    @State private var keys = Key.all
    @State private var held: (id: Int, from: CGPoint)?
    @State private var thrown: Date?

    /// Places are parts of the window.
    private let spots = [CGPoint(x: 0.15, y: 0.27), CGPoint(x: 0.39, y: 0.24), CGPoint(x: 0.62, y: 0.28), CGPoint(x: 0.24, y: 0.66), CGPoint(x: 0.48, y: 0.63), CGPoint(x: 0.71, y: 0.68)]
    private var spring: Spring { Spring(duration: duration, bounce: bounce) }

    var body: some View {
        GeometryReader { g in
            ZStack {
                Color(red: 0.87, green: 0.85, blue: 0.81)
                ForEach(spots.indices, id: \.self) { i in
                    Image(systemName: "plus").font(.system(size: 15, weight: .medium)).foregroundStyle(.black.opacity(0.35)).position(x: spots[i].x * g.size.width, y: spots[i].y * g.size.height)
                }
                ForEach(keys) { key in
                    let up = held?.id == key.id
                    Keycap(key: key, held: up).frame(width: key.size.width, height: key.size.height)
                        .rotationEffect(.degrees(key.turn)).scaleEffect(up ? 1.05 : 1)
                        .position(x: key.at.x * g.size.width, y: key.at.y * g.size.height).zIndex(up ? 1 : 0)
                        .gesture(drag(key.id, g.size)).accessibilityLabel(key.name)
                }
            }
            .animation(.snappy(duration: 0.2), value: held?.id)
        }
        .overlay(alignment: .topTrailing) {
            VStack(alignment: .leading, spacing: 16) {
                Curve(spring: spring, thrown: thrown).frame(height: 118)
                Text("\(over < 0.005 ? "No overshoot" : "Overshoots \(over.formatted(.percent.precision(.fractionLength(0))))"), settles in \(settled.formatted(.number.precision(.fractionLength(2)))) s")
                    .font(.system(size: 13, weight: .semibold)).monospacedDigit().lineLimit(1)
                Dial(name: "Duration", value: $duration, range: 0.1...1.5, text: "\(duration.formatted(.number.precision(.fractionLength(2)))) s")
                Dial(name: "Bounce", value: $bounce, range: -0.4...0.85, text: bounce.formatted(.number.precision(.fractionLength(2))))
                Dial(name: "Throw", value: $reach, range: 0...1.5, text: reach.formatted(.percent.precision(.fractionLength(0))))
            }
            .panel()
        }
    }

    /// How far past the end it goes, and when it has come within a hundredth of it for good. Both read off the curve itself.
    private var over: Double { (0...400).map { spring.value(target: 1.0, time: Double($0) / 100) }.max()! - 1 }
    private var settled: Double { Double((0...600).last { abs(spring.value(target: 1.0, time: Double($0) / 100) - 1) > 0.01 } ?? 0) / 100 }

    private func drag(_ id: Int, _ size: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 0).onChanged { v in
            guard let i = keys.firstIndex(where: { $0.id == id }) else { return }
            if held?.id != id { held = (id, keys[i].at) }
            guard let from = held?.from else { return }
            keys[i].at = CGPoint(x: from.x + v.translation.width / size.width, y: from.y + v.translation.height / size.height)
        }.onEnded { v in
            guard let i = keys.firstIndex(where: { $0.id == id }) else { return }
            // SwiftUI says where the drag would coast to. How much of that counts is up to the slider.
            let on = CGPoint(x: keys[i].at.x * size.width + (v.predictedEndTranslation.width - v.translation.width) * reach, y: keys[i].at.y * size.height + (v.predictedEndTranslation.height - v.translation.height) * reach)
            // A spot holds one key.
            let free = spots.filter { q in !keys.contains { $0.id != id && hypot($0.at.x - q.x, $0.at.y - q.y) < 0.01 } }
            let near = free.min { hypot($0.x * size.width - on.x, $0.y * size.height - on.y) < hypot($1.x * size.width - on.x, $1.y * size.height - on.y) }!
            held = nil; thrown = .now
            withAnimation(.spring(spring)) { keys[i].at = near; keys[i].turn += max(-24, min(24, v.velocity.width / 110)) }
        }
    }
}

/// The path of the spring from start to end, and where the last throw is on it now.
private struct Curve: View {
    let spring: Spring, thrown: Date?
    private let long = 1.8

    var body: some View {
        TimelineView(.animation(paused: thrown == nil)) { time in
            Canvas { c, size in
                let top = 1.85, spot = { (t: Double) in CGPoint(x: t / long * size.width, y: size.height * (1 - spring.value(target: 1.0, time: t) / top)) }
                c.stroke(Path { $0.move(to: CGPoint(x: 0, y: size.height * (1 - 1 / top))); $0.addLine(to: CGPoint(x: size.width, y: size.height * (1 - 1 / top))) }, with: .style(.primary.opacity(0.4)), style: StrokeStyle(lineWidth: 1.5, dash: [2, 5]))
                c.stroke(Path { p in p.move(to: spot(0)); for i in 1...240 { p.addLine(to: spot(long * Double(i) / 240)) } }, with: .style(.primary), style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                if let thrown { let p = spot(min(long, time.date.timeIntervalSince(thrown))); c.fill(Path(ellipseIn: CGRect(x: p.x - 7, y: p.y - 7, width: 14, height: 14)), with: .color(Color(red: 0.86, green: 0.27, blue: 0.17))) }
            }
        }
        .accessibilityLabel("The spring over time")
    }
}

struct Key: Identifiable {
    let id: Int, name: String, symbol: String, light: Color, body: Color, dark: Color, size: CGSize
    var at: CGPoint, turn: Double

    static let all = [
        Key(id: 0, name: "Slate key", symbol: "command", light: Color(red: 0.62, green: 0.82, blue: 0.88), body: Color(red: 0.33, green: 0.60, blue: 0.70), dark: Color(red: 0.13, green: 0.31, blue: 0.39), size: CGSize(width: 184, height: 154), at: CGPoint(x: 0.15, y: 0.27), turn: -8),
        Key(id: 1, name: "Moss key", symbol: "sparkles", light: Color(red: 0.75, green: 0.87, blue: 0.62), body: Color(red: 0.47, green: 0.65, blue: 0.38), dark: Color(red: 0.20, green: 0.34, blue: 0.17), size: CGSize(width: 142, height: 164), at: CGPoint(x: 0.62, y: 0.28), turn: 11),
        Key(id: 2, name: "Rose key", symbol: "point.topleft.down.curvedto.point.bottomright.up", light: Color(red: 0.96, green: 0.69, blue: 0.73), body: Color(red: 0.82, green: 0.42, blue: 0.51), dark: Color(red: 0.46, green: 0.17, blue: 0.25), size: CGSize(width: 194, height: 172), at: CGPoint(x: 0.48, y: 0.63), turn: 7),
        Key(id: 3, name: "Sand key", symbol: "square.grid.3x3.middle.filled", light: Color(red: 0.98, green: 0.87, blue: 0.60), body: Color(red: 0.88, green: 0.68, blue: 0.30), dark: Color(red: 0.51, green: 0.34, blue: 0.09), size: CGSize(width: 158, height: 142), at: CGPoint(x: 0.24, y: 0.66), turn: -14),
    ]
}

/// A keycap: a wide foot in the dark colour, and the dished top above it.
private struct Keycap: View {
    let key: Key, held: Bool

    var body: some View {
        let lift = held ? 7.0 : 15.0
        ZStack {
            KeycapShape(wobble: 0).fill(LinearGradient(colors: [key.dark, key.dark.mix(with: .black, by: 0.35)], startPoint: .top, endPoint: .bottom)).offset(y: lift)
            KeycapShape(wobble: 0).fill(LinearGradient(colors: [key.light, key.body], startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay { KeycapShape(wobble: 0).strokeBorder(LinearGradient(colors: [.white.opacity(0.8), .white.opacity(0.1)], startPoint: .top, endPoint: .bottom), lineWidth: 2) }
            KeycapShape(wobble: 0).inset(by: 15).fill(LinearGradient(colors: [key.body, key.light], startPoint: .topLeading, endPoint: .bottomTrailing)).opacity(0.75).blur(radius: 3)
            Image(systemName: key.symbol).font(.system(size: 40, weight: .semibold)).foregroundStyle(key.dark)
        }
        .compositingGroup()
        .shadow(color: .black.opacity(held ? 0.22 : 0.34), radius: held ? 30 : 13, y: held ? 40 : 22)
    }
}

struct KeycapShape: InsettableShape {
    var wobble: Double
    var insetAmount: CGFloat = 0

    var animatableData: AnimatablePair<Double, CGFloat> {
        get { AnimatablePair(wobble, insetAmount) }
        set {
            wobble = newValue.first
            insetAmount = newValue.second
        }
    }

    func path(in rect: CGRect) -> Path {
        let insetRect = rect.insetBy(dx: insetAmount, dy: insetAmount)
        let w = insetRect.width
        let h = insetRect.height
        let radius = min(w, h) * 0.28
        let wobbleX = w * 0.025 * wobble
        let wobbleY = h * 0.03 * wobble

        var path = Path()
        path.move(to: CGPoint(x: insetRect.minX + radius, y: insetRect.minY + wobbleY))
        path.addLine(to: CGPoint(x: insetRect.maxX - radius, y: insetRect.minY - wobbleY))
        path.addCurve(
            to: CGPoint(x: insetRect.maxX + wobbleX, y: insetRect.minY + radius),
            control1: CGPoint(x: insetRect.maxX - radius * 0.38, y: insetRect.minY - wobbleY),
            control2: CGPoint(x: insetRect.maxX + wobbleX, y: insetRect.minY + radius * 0.28)
        )
        path.addLine(to: CGPoint(x: insetRect.maxX - wobbleX, y: insetRect.maxY - radius))
        path.addCurve(
            to: CGPoint(x: insetRect.maxX - radius, y: insetRect.maxY - wobbleY),
            control1: CGPoint(x: insetRect.maxX - wobbleX, y: insetRect.maxY - radius * 0.28),
            control2: CGPoint(x: insetRect.maxX - radius * 0.38, y: insetRect.maxY - wobbleY)
        )
        path.addLine(to: CGPoint(x: insetRect.minX + radius, y: insetRect.maxY + wobbleY))
        path.addCurve(
            to: CGPoint(x: insetRect.minX - wobbleX, y: insetRect.maxY - radius),
            control1: CGPoint(x: insetRect.minX + radius * 0.38, y: insetRect.maxY + wobbleY),
            control2: CGPoint(x: insetRect.minX - wobbleX, y: insetRect.maxY - radius * 0.28)
        )
        path.addLine(to: CGPoint(x: insetRect.minX + wobbleX, y: insetRect.minY + radius))
        path.addCurve(
            to: CGPoint(x: insetRect.minX + radius, y: insetRect.minY + wobbleY),
            control1: CGPoint(x: insetRect.minX + wobbleX, y: insetRect.minY + radius * 0.28),
            control2: CGPoint(x: insetRect.minX + radius * 0.38, y: insetRect.minY + wobbleY)
        )
        return path
    }

    func inset(by amount: CGFloat) -> some InsettableShape {
        var copy = self
        copy.insetAmount += amount
        return copy
    }
}

