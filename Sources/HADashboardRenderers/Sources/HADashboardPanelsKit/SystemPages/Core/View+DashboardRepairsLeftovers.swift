import HADashboardUIKit
import SwiftUI

public extension View {
    /// Presents what ``DashboardRepairsLeftoverButtons`` asks for, each in a sheet with a stack of
    /// its own, as the frontend shows them in dialogs over the repairs.
    func dashboardRepairsLeftovers(
        host: some DashboardPanelsHost,
        shown: Binding<DashboardRepairsLeftover?>
    ) -> some View {
        modifier(DashboardRepairsLeftoversModifier(host: host, shown: shown))
    }
}

private struct DashboardRepairsLeftoversModifier<Host: DashboardPanelsHost>: ViewModifier {
    @ObservedObject var host: Host
    @Binding var shown: DashboardRepairsLeftover?

    func body(content: Content) -> some View {
        content.sheet(item: $shown) { leftover in
            if let pagesHost = host as? any DashboardSystemPagesHost {
                Self.page(leftover, host: pagesHost)
            }
        }
    }

    /// Opens the host's own type, which the pages are generic over.
    @MainActor
    private static func page(_ leftover: DashboardRepairsLeftover, host: some DashboardSystemPagesHost) -> AnyView {
        AnyView(
            NavigationStack {
                switch leftover {
                case .systemInformation:
                    DashboardSystemInformationPage(host: host)
                case .integrationStartup:
                    DashboardIntegrationStartupPage(host: host)
                }
            }
            .modifier(host.surroundings())
        )
    }
}
