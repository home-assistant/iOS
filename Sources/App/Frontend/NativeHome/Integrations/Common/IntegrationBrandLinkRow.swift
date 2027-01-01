import HADashboardPanelsKit
import SwiftUI

/// A row of a system's list that leads to another page by its address, with a picture in the icon's
/// place: an integration's brand icon, or an app's. ``DashboardConfigNavigationRow`` draws the rows
/// whose icon is one of the font's.
struct IntegrationBrandLinkRow<Icon: View>: View {
    private let path: String
    private let title: String
    private let description: String?
    private let onUnavailable: () -> Void
    private let icon: Icon

    /// - Parameter onUnavailable: what a tap does when the host does not draw the page.
    init(
        path: String,
        title: String,
        description: String? = nil,
        onUnavailable: @escaping () -> Void,
        @ViewBuilder icon: () -> Icon
    ) {
        self.path = path
        self.title = title
        self.description = description
        self.onUnavailable = onUnavailable
        self.icon = icon()
    }

    var body: some View {
        HStack(spacing: .zero) {
            icon
                .frame(width: 40, alignment: .leading)
            DashboardConfigNavigationRow(
                path: path,
                title: title,
                description: description,
                onUnavailable: onUnavailable
            )
        }
    }
}

#Preview {
    NavigationStack {
        HAInsetList {
            IntegrationBrandLinkRow(
                path: ZHARoute.dashboard.address,
                title: "SkyConnect",
                onUnavailable: {},
                icon: { DashboardIntegrationIcon(domain: "zha", size: 24) }
            )
        }
    }
}
