import HADashboardUIKit
import SwiftUI

/// The integrations the server has loaded, as the pages of this folder ask for them: from the
/// server's configuration as it is now (`get_config`), or from what the context last knew when
/// the server does not answer.
@MainActor
enum SystemPagesComponents {
    static func load(_ host: some DashboardSystemPagesHost) async -> Set<String> {
        if case let .success(value) = await host.systemPages(.coreConfig) {
            let components = CoreConfiguration(value: value).components
            if !components.isEmpty {
                return components
            }
        }
        return host.context.hass.components
    }

    /// Whether the server runs a Supervisor (Home Assistant OS or Supervised).
    static func hasSupervisor(_ host: some DashboardSystemPagesHost) async -> Bool {
        await load(host).contains("hassio")
    }
}
