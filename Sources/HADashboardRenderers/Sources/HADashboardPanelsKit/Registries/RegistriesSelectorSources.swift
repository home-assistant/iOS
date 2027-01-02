import HADashboardUIKit
import SwiftUI

/// Reads what the forms' pickers offer that the dashboard's context does not hold.
@MainActor
enum RegistriesSelectorSources {
    /// The labels and the integrations' entries, each left empty when it could not be read.
    static func load(from host: some DashboardPanelsHost) async -> DashboardSelectorSources {
        async let labels = host.config(.labels)
        async let entries = host.config(.configEntries(types: []))
        var sources = DashboardSelectorSources()
        if case let .success(value) = await labels {
            sources.labels = ConfigLabel.list(from: value)
        }
        if case let .success(value) = await entries {
            sources.configEntries = ConfigEntry.list(from: value)
        }
        return sources
    }
}
