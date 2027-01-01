import HADashboardUIKit
import SwiftUI

public extension View {
    /// Shows the restart dialog (``DashboardRestartPage``) in a sheet while `isPresented` is set,
    /// on a host that answers the system pages' requests (``DashboardSystemPagesHost``); on any
    /// other host nothing is shown (`offersDashboardRestartDialog(_:)` tells which it is).
    func dashboardRestartDialog(host: some DashboardPanelsHost, isPresented: Binding<Bool>) -> some View {
        modifier(DashboardRestartDialogModifier(host: host, isPresented: isPresented))
    }
}

/// Whether a host can show the restart dialog: one that answers the system pages' requests.
@MainActor
public func offersDashboardRestartDialog(_ host: some DashboardPanelsHost) -> Bool {
    host is any DashboardSystemPagesHost
}

private struct DashboardRestartDialogModifier<Host: DashboardPanelsHost>: ViewModifier {
    @ObservedObject var host: Host
    @Binding var isPresented: Bool

    func body(content: Content) -> some View {
        content.sheet(isPresented: $isPresented) {
            if let pagesHost = host as? any DashboardSystemPagesHost {
                Self.page(pagesHost)
                    .modifier(host.surroundings())
            }
        }
    }

    /// The dialog on the host as what it is, in a stack of its own.
    private static func page(_ host: some DashboardSystemPagesHost) -> AnyView {
        AnyView(
            NavigationStack {
                DashboardRestartPage(host: host)
            }
            .presentationDetents([.medium, .large])
        )
    }
}
