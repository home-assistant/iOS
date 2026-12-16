import Shared
import SwiftUI

/// A tile counting something only an administrator acts on: the app's side of the frontend's
/// `hui-repairs-card`, `hui-updates-card` and `hui-discovered-devices-card`.
///
/// It draws nothing for a user who is not an administrator, and nothing while it has nothing to
/// count when its configuration asks for that.
struct DashboardSystemSummaryCardView: View {
    @EnvironmentObject private var context: DashboardContext
    /// The updates count is read from every `update` entity.
    @ObservedObject private var states: DashboardStateStore

    private let kind: DashboardSystemSummaryKind
    private let card: HADashboardSystemSummaryCard

    init(kind: DashboardSystemSummaryKind, card: HADashboardSystemSummaryCard, states: DashboardStateStore) {
        self.kind = kind
        self.card = card
        self.states = states
    }

    private typealias Strings = L10n.NativeHome

    var body: some View {
        let count: Int? = switch kind {
        case .repairs: context.repairsCount
        case .updates: context.installableUpdateCount
        case .discoveredDevices: context.discoveredDevicesCount
        }
        // Until the server has answered there is no telling whether the card is empty.
        let isHidden = context.hass.user?.isAdmin != true || (card.hidesWhenEmpty && (count ?? 0) == 0)
        if !isHidden {
            let count = count ?? 0
            let icon: MaterialDesignIcons = switch kind {
            case .repairs: .wrenchIcon
            case .updates: .packageUpIcon
            case .discoveredDevices: .devicesIcon
            }
            let title: String = switch kind {
            case .repairs: Strings.Repairs.title
            case .updates: Strings.Updates.title
            case .discoveredDevices: Strings.DiscoveredDevices.title
            }
            let status: String = switch (kind, count) {
            case (.repairs, 0): Strings.Repairs.none
            case (.repairs, 1): Strings.Repairs.Count.one(count)
            case (.repairs, _): Strings.Repairs.Count.other(count)
            case (.updates, 0): Strings.Updates.none
            case (.updates, 1): Strings.Updates.Count.one(count)
            case (.updates, _): Strings.Updates.Count.other(count)
            case (.discoveredDevices, 0): Strings.DiscoveredDevices.none
            case (.discoveredDevices, 1): Strings.DiscoveredDevices.Count.one(count)
            case (.discoveredDevices, _): Strings.DiscoveredDevices.Count.other(count)
            }
            // Each card has a place it leads to when its configuration names none.
            let fallback: HADashboardAction = switch kind {
            case .repairs: .navigate(path: "/config/repairs", replace: false)
            case .updates: .navigate(path: "/config/updates", replace: false)
            case .discoveredDevices: .navigate(path: "/config/integrations/dashboard", replace: false)
            }
            // `--tile-color`: the warning color for repairs, the info color for the other two.
            let color: Color = kind == .repairs ? FrontendColors.warningColor.color : FrontendColors.infoColor.color
            HATileCard(
                icon: icon,
                color: color,
                primary: title,
                secondary: status,
                vertical: card.isVertical,
                isActive: true,
                onTap: { context.run(card.tapAction, fallback: fallback) },
                showsIconBackground: false
            )
        }
    }
}

#Preview {
    VStack {
        DashboardSystemSummaryCardView(
            kind: .repairs,
            card: DashboardPreviewFixtures.systemSummary,
            states: DashboardPreviewFixtures.context.states
        )
        DashboardSystemSummaryCardView(
            kind: .updates,
            card: DashboardPreviewFixtures.systemSummary,
            states: DashboardPreviewFixtures.context.states
        )
    }
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
