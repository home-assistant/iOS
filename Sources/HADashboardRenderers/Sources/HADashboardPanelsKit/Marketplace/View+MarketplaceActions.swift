import HADashboardUIKit
import SwiftUI

extension View {
    /// Shows what a repository's actions show: their sheets, questions, flows and what went wrong,
    /// and the pages they lead to.
    func marketplaceActions(_ actions: MarketplaceActions<some DashboardMarketplaceHost>) -> some View {
        modifier(MarketplaceActionsModifier(actions: actions))
    }
}

private struct MarketplaceActionsModifier<Host: DashboardMarketplaceHost>: ViewModifier {
    @Environment(\.dashboardMarketplaceStrings) private var strings
    @ObservedObject var actions: MarketplaceActions<Host>

    private var host: Host { actions.host }

    func body(content: Content) -> some View {
        content
            .sheet(item: $actions.sheet, onDismiss: actions.sheetIsGone) { sheet in
                Group {
                    switch sheet {
                    case let .install(request):
                        MarketplaceInstallSheet(request: request, actions: actions)
                    case let .inUse(use):
                        MarketplaceInUseSheet(use: use) {
                            actions.deleteAndUninstall(use)
                        } onOpenIntegration: { domain in
                            actions.sheet = nil
                            actions.openIntegration(domain)
                        }
                    }
                }
                .modifier(host.surroundings())
            }
            .integrationConfirmation($actions.question)
            .marketplaceNotice($actions.notice)
            .marketplaceGitHubConnection(actions.gitHub, host: host)
            .dashboardDataEntryFlow(host: host, start: $actions.flow) { step in
                actions.finishFlow(step)
            }
            .dashboardRestartDialog(host: host, isPresented: $actions.isRestarting)
            .integrationPush($actions.path) { path in
                host.presentUnavailable(path)
            }
            .onAppear {
                actions.strings = strings
            }
    }
}
