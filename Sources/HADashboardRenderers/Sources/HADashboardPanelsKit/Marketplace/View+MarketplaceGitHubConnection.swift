import HADashboardUIKit
import SwiftUI

extension View {
    /// Shows what connecting GitHub shows: its flow, the offer to connect and what went wrong.
    func marketplaceGitHubConnection<Host: DashboardMarketplaceHost>(
        _ connection: MarketplaceGitHubConnection<Host>,
        host: Host
    ) -> some View {
        modifier(MarketplaceGitHubConnectionModifier(connection: connection, host: host))
    }
}

private struct MarketplaceGitHubConnectionModifier<Host: DashboardMarketplaceHost>: ViewModifier {
    @ObservedObject var connection: MarketplaceGitHubConnection<Host>
    let host: Host

    func body(content: Content) -> some View {
        content
            .dashboardDataEntryFlow(host: host, start: $connection.flow) { step in
                connection.finish(step)
            }
            .integrationConfirmation($connection.question)
            .marketplaceNotice($connection.notice)
    }
}
