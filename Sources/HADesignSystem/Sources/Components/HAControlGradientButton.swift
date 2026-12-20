#if !os(watchOS)
import SwiftUI

/// A square control button painted with a run of colours instead of a glyph: the axis of a
/// light's colour that is folded away, showing what its slider would set, which a tap opens.
///
/// Frontend counterpart: the `ha-control-button` with a `.preview` that
/// `hui-light-color-card-feature` draws for its folded axis.
public struct HAControlGradientButton: View {
    private let gradient: Gradient
    private let label: String
    private let isDisabled: Bool
    private let size: CGFloat
    private let cornerRadius: CGFloat
    private let action: () -> Void

    @Environment(\.haControlCornerRadius) private var containerCornerRadius

    /// - Parameters:
    ///   - gradient: the colours, from the leading edge to the trailing one.
    ///   - label: what the button opens, for assistive technologies.
    ///   - size: the side of the square: a card feature's height.
    public init(
        gradient: Gradient,
        label: String,
        isDisabled: Bool = false,
        size: CGFloat = 42,
        cornerRadius: CGFloat = DesignSystem.CornerRadius.one,
        action: @escaping () -> Void
    ) {
        self.gradient = gradient
        self.label = label
        self.isDisabled = isDisabled
        self.size = size
        self.cornerRadius = cornerRadius
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            LinearGradient(gradient: gradient, startPoint: .leading, endPoint: .trailing)
                // `ha-control-button[disabled] .preview`.
                .opacity(isDisabled ? 0.2 : 1)
        }
        .buttonStyle(.haControl)
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: containerCornerRadius ?? cornerRadius))
        .disabled(isDisabled)
        .accessibilityLabel(Text(label))
    }
}

#Preview {
    HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
        HAControlGradientButton(gradient: Gradient(colors: [.red, .yellow, .green, .blue, .purple]), label: "Hue") {}
        HAControlGradientButton(gradient: Gradient(colors: [.white, .orange]), label: "Saturation") {}
        HAControlGradientButton(gradient: Gradient(colors: [.white, .orange]), label: "Saturation", isDisabled: true) {}
    }
    .padding()
}

extension HAControlGradientButton: FrontendComponent {
    public static var frontendComponentName: String { "hui-light-color-card-feature" }
    public static var frontendComponentVersion: String { "2026-12-18" }
}

#endif
