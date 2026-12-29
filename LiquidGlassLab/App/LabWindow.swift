import SwiftUI

enum Experiment: String, CaseIterable, Identifiable {
    case lens = "Lens", springs = "Springs", system = "Apple’s glass"
    var id: Self { self }
}

/// The whole window is the experiment. What it is made of, and which one it is, floats on top.
struct LabWindow: View {
    @AppStorage("experiment") private var experiment: Experiment = .lens
    @AppStorage("scene") private var scene: Scenery = .poppies

    var body: some View {
        ZStack {
            switch experiment {
            case .lens: LensLab(scene: scene)
            case .springs: SpringLab()
            case .system: SystemLab(scene: scene)
            }
        }
        .overlay(alignment: .bottom) {
            Choice(options: Experiment.allCases, value: $experiment) { Text($0.rawValue) }
                .labSurface(in: Capsule())
                .padding(.bottom, 22)
        }
        .overlay(alignment: .bottomLeading) {
            if experiment != .springs { SceneryPicker(scene: $scene).padding(22) }
        }
        .ignoresSafeArea()
        // Black writing on light glass, whatever the system setting is.
        .preferredColorScheme(.light)
    }
}

/// What lies behind the glass.
enum Scenery: String, CaseIterable, Identifiable {
    case poppies = "Poppies", lines = "Lines", letters = "Letters"
    var id: Self { self }
}

struct SceneryView: View {
    let scene: Scenery
    private static let poppies = NSImage(named: "poppies") ?? NSImage()

    var body: some View {
        switch scene {
        case .poppies: Image(nsImage: Self.poppies).resizable().aspectRatio(contentMode: .fill)
        case .lines: Lines()
        case .letters: Letters()
        }
    }

    /// Straight lines show best how much the glass bends them.
    private struct Lines: View {
        var body: some View {
            Canvas { c, size in
                c.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(red: 0.96, green: 0.94, blue: 0.89)))
                let ink = [Color(red: 0.86, green: 0.25, blue: 0.17), Color(red: 0.10, green: 0.32, blue: 0.62), Color(red: 0.95, green: 0.68, blue: 0.13), Color(red: 0.09, green: 0.42, blue: 0.33)]
                for (i, x) in stride(from: 14.0, to: size.width, by: 38).enumerated() { c.fill(Path(CGRect(x: x, y: 0, width: 13, height: size.height)), with: .color(ink[i % 4])) }
                for y in stride(from: 20.0, to: size.height, by: 38) { c.fill(Path(CGRect(x: 0, y: y, width: size.width, height: 2)), with: .color(.black.opacity(0.75))) }
            }
        }
    }

    private struct Letters: View {
        var body: some View {
            GeometryReader { g in
                VStack(alignment: .leading, spacing: -g.size.height * 0.045) {
                    ForEach(["Glass is", "clear until", "it bends"], id: \.self) { Text($0).fixedSize() }
                }
                .font(.system(size: min(g.size.height * 0.3, g.size.width * 0.19), weight: .black))
                .tracking(-g.size.height * 0.008)
                .foregroundStyle(Color(red: 0.98, green: 0.92, blue: 0.84))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(red: 0.83, green: 0.22, blue: 0.13))
            }
        }
    }
}

struct SceneryPicker: View {
    @Binding var scene: Scenery

    var body: some View {
        HStack(spacing: 8) {
            ForEach(Scenery.allCases) { s in
                Button { scene = s } label: {
                    SceneryView(scene: s).frame(width: 480, height: 330).scaleEffect(56 / 480).frame(width: 56, height: 38)
                        .clipShape(.rect(cornerRadius: 9))
                        .overlay { RoundedRectangle(cornerRadius: 9).strokeBorder(.white, lineWidth: s == scene ? 3 : 1) }
                }
                .buttonStyle(.plain).accessibilityLabel(s.rawValue).accessibilityAddTraits(s == scene ? .isSelected : [])
                .help(s.rawValue)
            }
        }
        .shadow(color: .black.opacity(0.25), radius: 8, y: 3)
    }
}
