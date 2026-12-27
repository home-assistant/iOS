import HADashboardPanelsKit
import SwiftUI

/// A row of a grouped list that leads to another page by its address on the server
/// (`ha-md-list-item` with an `href` and `ha-icon-next`). The host decides where an address
/// goes (``SwiftUICore/EnvironmentValues/dashboardConfigDestination``): the page it hands back is
/// pushed; for an address it draws nothing for, the row says the page has no native version yet.
struct IntegrationLinkRow: View {
    @Environment(\.dashboardConfigDestination) private var destination
    private let path: String
    private let headline: String
    private let supportingText: String?
    private let icon: MaterialDesignIcons?
    private let onUnavailable: () -> Void
    @State private var isPushed = false

    /// - Parameter onUnavailable: what a tap does when the host does not draw the page.
    init(
        path: String,
        headline: String,
        supportingText: String? = nil,
        icon: MaterialDesignIcons? = nil,
        onUnavailable: @escaping () -> Void
    ) {
        self.path = path
        self.headline = headline
        self.supportingText = supportingText
        self.icon = icon
        self.onUnavailable = onUnavailable
    }

    var body: some View {
        HAListItemButton(headline: headline, supportingText: supportingText, icon: icon) {
            if destination(path) != nil {
                isPushed = true
            } else {
                onUnavailable()
            }
        }
        .navigationDestination(isPresented: $isPushed) {
            destination(path)
        }
        .haThemedFont()
    }
}

#Preview {
    NavigationStack {
        HAGroupedList {
            IntegrationLinkRow(
                path: "/config/zha/network-info",
                headline: "Network information",
                supportingText: "Channel 15",
                icon: .informationOutlineIcon,
                onUnavailable: {}
            )
        }
        .padding()
    }
}
