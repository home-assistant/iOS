#if os(tvOS)
import SwiftUI

/// The `error` card: what is shown in place of a card that could not be built. Only an administrator,
/// who can fix it, reads what went wrong.
struct TVErrorCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme

    let card: HADashboardErrorCard

    var body: some View {
        let isWarning = card.severity == .warning
        let color = theme.color(isWarning ? .warning : .error)
        TVPanel {
            HStack(spacing: 24) {
                MaterialIcon(icon: isWarning ? .alertOutlineIcon : .alertCircleOutlineIcon, size: 44)
                    .foregroundStyle(color)
                    .frame(width: TVDashboardMetrics.iconCircle, height: TVDashboardMetrics.iconCircle)
                    .background(color.opacity(0.2), in: Circle())
                // Shown when there is nobody to ask, as the frontend does before it knows the user.
                if context.hass.user?.isAdmin ?? true {
                    TVCardText(text: card.error ?? (
                        isWarning ? context.strings.configurationWarning : context.strings.configurationError
                    ))
                    .font(.system(size: 27, weight: .medium))
                }
            }
        }
    }
}
#endif
