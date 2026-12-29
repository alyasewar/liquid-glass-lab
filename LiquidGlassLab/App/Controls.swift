import SwiftUI

extension View {
    /// The system's own glass where there is any, and a blurred material before macOS 26.
    @ViewBuilder func labSurface(in shape: some Shape) -> some View {
        if #available(macOS 26.0, *) { glassEffect(.regular, in: shape) } else { background(.regularMaterial, in: shape) }
    }

    /// A small panel of controls at the right edge of the window.
    func panel() -> some View {
        padding(20).frame(width: 288).labSurface(in: .rect(cornerRadius: 26)).padding(22)
    }
}

/// A row of words, one of them chosen.
struct Choice<Option: Hashable & Identifiable, Label: View>: View {
    let options: [Option]
    @Binding var value: Option
    var fill = false
    @ViewBuilder let label: (Option) -> Label
    @Namespace private var space

    var body: some View {
        HStack(spacing: 0) {
            ForEach(options) { o in
                Button { withAnimation(.snappy(duration: 0.28)) { value = o } } label: {
                    label(o).font(.system(size: fill ? 12.5 : 13, weight: .semibold)).lineLimit(1).fixedSize(horizontal: fill, vertical: false).padding(.horizontal, fill ? 4 : 16).frame(maxWidth: fill ? .infinity : nil).frame(height: 34)
                        .foregroundStyle(o == value ? Color.white : .black)
                        .background { if o == value { Capsule().fill(.black).matchedGeometryEffect(id: "chosen", in: space) } }
                        .contentShape(.capsule)
                }
                .buttonStyle(.plain).accessibilityAddTraits(o == value ? .isSelected : [])
            }
        }
        .padding(4)
    }
}

/// A named number that can be changed.
struct Dial: View {
    let name: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let text: String

    var body: some View {
        VStack(spacing: 5) {
            HStack { Text(name); Spacer(); Text(text).monospacedDigit() }.font(.system(size: 13, weight: .semibold))
            Slider(value: $value, in: range).labelsHidden().tint(.primary).accessibilityLabel(name).accessibilityValue(text)
        }
    }
}
