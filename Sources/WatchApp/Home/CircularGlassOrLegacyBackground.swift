#if os(watchOS)
import Shared
import SwiftUI

private struct CircularGlassOrLegacyBackgroundModifier: ViewModifier {
    let tint: Color?

    func body(content: Content) -> some View {
        Group {
            if #available(watchOS 26.0, *) {
                content
                    .frame(width: 30, height: 30)
                    .padding(DesignSystem.Spaces.half)
                    .glassEffect(.clear.interactive().tint(tint), in: .circle)
                    .contentShape(Circle())
            } else {
                content
                    .padding(DesignSystem.Spaces.half)
                    .background(.black)
                    .clipShape(.circle)
            }
        }
    }
}

extension View {
    /// Applies a circular glass effect on watchOS 26+, otherwise falls back to padding + black background.
    func circularGlassOrLegacyBackground(tint: Color? = nil) -> some View {
        modifier(CircularGlassOrLegacyBackgroundModifier(tint: tint))
    }

    /// The platter of a watch home item, the same as the home dashboard's tiles have: flat, a little lighter
    /// than the screen, or in the color the user picked.
    private func watchHomeItemPlatter(tint: Color?) -> some View {
        let shape = RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.two, style: .continuous)
        return background(tint ?? .white.opacity(0.14), in: shape)
            .contentShape(shape)
    }

    /// A watch home item as wide as the row, with no horizontal margin. Apply to the item's `Button`.
    ///
    /// The plain button style keeps the tap handled by SwiftUI's own press gesture rather than the
    /// platform's default list-button treatment.
    func watchHomeItemRowStyle(tint: Color?) -> some View {
        buttonStyle(.plain)
            .watchHomeItemPlatter(tint: tint)
            .listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets(
                top: DesignSystem.Spaces.micro,
                leading: .zero,
                bottom: DesignSystem.Spaces.micro,
                trailing: .zero
            ))
    }

    func watchHomeItemGridStyle(tint: Color?) -> some View {
        buttonStyle(.plain)
            .frame(maxWidth: .infinity)
            .aspectRatio(1, contentMode: .fit)
            .watchHomeItemPlatter(tint: tint)
    }
}

#endif
