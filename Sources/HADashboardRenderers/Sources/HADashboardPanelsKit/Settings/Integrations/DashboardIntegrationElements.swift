import HADashboardUIKit
import SwiftUI

/// What the integrations that have a panel of their own add to the settings' pages of an
/// integration and of a device (the frontend's `getConfigPanelPath` links and its
/// `device-detail/integration-elements`): the settings' pages ask for it here and know nothing of
/// the panels. Set through ``SwiftUICore/EnvironmentValues/dashboardIntegrationElements``; a host
/// that sets nothing gets pages without these parts.
public struct DashboardIntegrationElements {
    /// The sections an integration's page shows under its icon: the way to its panel and, for a
    /// protocol, "Add device". `nil` for an integration that has neither.
    public var integrationPage: @MainActor (_ domain: String, _ entries: [ConfigEntry]) -> AnyView?
    /// The address of the panel an entry's "Configure" leads to, instead of the entry's options.
    /// `nil` for an entry that is configured through its options.
    public var entryPanelAddress: @MainActor (_ entry: ConfigEntry) -> String?
    /// The sections a device's page shows under what the device is: what its integrations say of
    /// it and what they offer to do with it. `nil` for a device whose integrations add nothing.
    ///
    /// - Parameter domains: the domains of the integrations the device comes from, the main one
    ///   first.
    public var devicePage: @MainActor (_ device: ConfigDevice, _ domains: [String]) -> AnyView?

    public init(
        integrationPage: @escaping @MainActor (_ domain: String, _ entries: [ConfigEntry]) -> AnyView? = { _, _ in
            nil
        },
        entryPanelAddress: @escaping @MainActor (_ entry: ConfigEntry) -> String? = { _ in nil },
        devicePage: @escaping @MainActor (_ device: ConfigDevice, _ domains: [String]) -> AnyView? = { _, _ in nil }
    ) {
        self.integrationPage = integrationPage
        self.entryPanelAddress = entryPanelAddress
        self.devicePage = devicePage
    }
}
