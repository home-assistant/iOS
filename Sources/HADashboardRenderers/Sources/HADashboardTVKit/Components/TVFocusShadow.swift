#if os(tvOS)
import SwiftUI

/// The shadow under what the remote is on, which lifts it off the page.
struct TVFocusShadow: ViewModifier {
    @Environment(\.dashboardTheme) private var theme

    let isFocused: Bool
    /// How dark it is on a dark theme.
    let opacity: Double
    let radius: CGFloat
    let y: CGFloat

    /// How much of it a light theme draws: black shows far more on a light page than on a dark one.
    static let lightStrength = 0.5

    func body(content: Content) -> some View {
        let strength = theme.isDark ? 1 : Self.lightStrength
        content.shadow(
            color: .black.opacity(isFocused ? opacity * strength : 0),
            radius: radius,
            y: y * strength
        )
    }
}

extension View {
    /// Lifts the view off the page while the remote is on it.
    func focusShadow(_ isFocused: Bool, opacity: Double = 0.45, radius: CGFloat = 24, y: CGFloat = 16) -> some View {
        modifier(TVFocusShadow(isFocused: isFocused, opacity: opacity, radius: radius, y: y))
    }
}

#Preview {
    RoundedRectangle(cornerRadius: TVDashboardMetrics.cornerRadius, style: .continuous)
        .fill(.white)
        .frame(width: 400, height: 116)
        .focusShadow(true)
        .padding(80)
        .background { TVDashboardBackground() }
        .environment(\.dashboardTheme, ResolvedTheme.light.onTelevision)
}
#endif
