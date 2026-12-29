import SwiftUI

/// The glass that comes with macOS 26, with the few things Apple lets you change.
struct SystemLab: View {
    let scene: Scenery
    private enum Look: String, CaseIterable, Identifiable { case regular = "Regular", clear = "Clear", tinted = "Tinted"; var id: Self { self } }
    private struct Piece: Identifiable { let id: Int, symbol: String, size: CGSize; var at: CGPoint }

    @State private var look = Look.regular
    @State private var spacing = 60.0
    @State private var pieces = [Piece(id: 0, symbol: "magnifyingglass", size: CGSize(width: 260, height: 84), at: CGPoint(x: 0.40, y: 0.36)), Piece(id: 1, symbol: "plus", size: CGSize(width: 84, height: 84), at: CGPoint(x: 0.56, y: 0.36)), Piece(id: 2, symbol: "heart.fill", size: CGSize(width: 150, height: 150), at: CGPoint(x: 0.32, y: 0.66)), Piece(id: 3, symbol: "camera.fill", size: CGSize(width: 112, height: 112), at: CGPoint(x: 0.47, y: 0.68))]
    @State private var held: (id: Int, from: CGPoint)?

    var body: some View {
        GeometryReader { g in
            ZStack {
                SceneryView(scene: scene).frame(width: g.size.width, height: g.size.height).clipped()
                if #available(macOS 26.0, *) {
                    GlassEffectContainer(spacing: spacing) {
                        ZStack { ForEach($pieces) { $p in
                            Image(systemName: p.symbol).font(.system(size: p.size.height * 0.3, weight: .semibold)).frame(width: p.size.width, height: p.size.height)
                                .glassEffect(glass, in: Capsule()).position(x: p.at.x * g.size.width, y: p.at.y * g.size.height).gesture(drag($p, g.size))
                        } }
                    }
                } else {
                    ForEach($pieces) { $p in
                        Image(systemName: p.symbol).font(.system(size: p.size.height * 0.3, weight: .semibold)).frame(width: p.size.width, height: p.size.height)
                            .background(.ultraThinMaterial, in: Capsule()).position(x: p.at.x * g.size.width, y: p.at.y * g.size.height).gesture(drag($p, g.size))
                    }
                    Text("This Mac has no Liquid Glass. It came with macOS 26.").font(.headline).padding(14).background(.regularMaterial, in: Capsule()).frame(maxHeight: .infinity, alignment: .top).padding(.top, 40)
                }
            }
        }
        .overlay(alignment: .topTrailing) {
            VStack(alignment: .leading, spacing: 16) {
                Choice(options: Look.allCases, value: $look, fill: true) { Text($0.rawValue) }.padding(.horizontal, -8)
                Dial(name: "Joins within", value: $spacing, range: 0...160, text: "\(Int(spacing)) pt")
            }
            .panel()
        }
    }

    @available(macOS 26.0, *) private var glass: Glass {
        switch look { case .regular: .regular.interactive(); case .clear: .clear.interactive(); case .tinted: .regular.tint(.orange.opacity(0.7)).interactive() }
    }

    private func drag(_ p: Binding<Piece>, _ size: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 1).onChanged { v in
            if held?.id != p.wrappedValue.id { held = (p.wrappedValue.id, p.wrappedValue.at) }
            guard let from = held?.from else { return }
            p.wrappedValue.at = CGPoint(x: min(0.97, max(0.03, from.x + v.translation.width / size.width)), y: min(0.95, max(0.05, from.y + v.translation.height / size.height)))
        }.onEnded { _ in held = nil }
    }
}
