#if !os(watchOS)
import SwiftUI

/// The box a field of the frontend's forms sits in: a quiet fill with its upper corners rounded
/// and a line under it, which thickens and takes the primary colour while the field is in use.
/// What `ha-input` and `ha-select` share in their Material appearance.
public struct HAFormFieldBox<Content: View>: View {
    private let isFocused: Bool
    private let content: Content

    public init(isFocused: Bool = false, @ViewBuilder content: () -> Content) {
        self.isFocused = isFocused
        self.content = content()
    }

    /// `wa-input::part(base)`: how tall a field is.
    public static var height: CGFloat { 56 }

    public var body: some View {
        content
            .padding(.horizontal, DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, minHeight: Self.height, maxHeight: Self.height, alignment: .leading)
            .background(Color.haFormBackground)
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(isFocused ? Color.haPrimary : Color.haBorderNeutralLoud)
                    .frame(height: isFocused ? 2 : 1)
            }
            .clipShape(TopRoundedRectangle(cornerRadius: DesignSystem.CornerRadius.half))
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HAFormFieldBox { Text(verbatim: "At rest") }
        HAFormFieldBox(isFocused: true) { Text(verbatim: "In use") }
    }
    .padding()
}
#endif
