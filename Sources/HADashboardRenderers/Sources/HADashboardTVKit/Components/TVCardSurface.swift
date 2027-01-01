#if os(tvOS)
import SwiftUI

/// The look of anything the remote can stop on, for ``TVCardButtonStyle`` and ``TVHoldableCard``.
struct TVCardSurface<Label: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dashboardTheme) private var theme

    let label: Label
    let isFocused: Bool
    let isPressed: Bool
    let fill: Color?
    let cornerRadius: CGFloat
    var focus = TVCardFocus.light

    var body: some View {
        label
            .environment(\.isCardFocused, isLight)
            .background { TVCardBackground(fill: isLight ? theme.focusFill : fill, cornerRadius: cornerRadius) }
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            // What fills its card with a picture has no background to turn light.
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(theme.focusFill.opacity(isFocused ? 1 : 0), lineWidth: TVDashboardMetrics.borderWidth)
            }
            .scaleEffect(scale)
            // One shadow for all of it, not one inside it for each thing on it.
            .compositingGroup()
            .focusShadow(isFocused)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.18), value: isFocused)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.1), value: isPressed)
    }

    private var scale: CGFloat {
        guard isFocused, !reduceMotion else {
            return 1
        }
        return isPressed ? 1 : focus == .light ? TVDashboardMetrics.focusedScale : TVDashboardMetrics.borderedScale
    }

    private var isLight: Bool {
        isFocused && focus == .light
    }
}

#Preview {
    HStack(spacing: 40) {
        TVCardSurface(
            label: Text(verbatim: "At rest").padding(40),
            isFocused: false,
            isPressed: false,
            fill: nil,
            cornerRadius: TVDashboardMetrics.cornerRadius
        )
        TVCardSurface(
            label: Text(verbatim: "In focus").padding(40),
            isFocused: true,
            isPressed: false,
            fill: nil,
            cornerRadius: TVDashboardMetrics.cornerRadius
        )
    }
}
#endif
