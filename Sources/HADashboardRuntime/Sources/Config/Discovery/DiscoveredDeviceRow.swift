import Foundation

/// A device the integrations discovered, as the list of discovered devices shows it.
public struct DiscoveredDeviceRow: Identifiable, Equatable, Sendable {
    public var id: String {
        flow.flowId
    }

    public let flow: DiscoveredFlow
    /// `localizeConfigFlowTitle`.
    public let title: String
    /// What the integration is called.
    public let integration: String

    public init(flow: DiscoveredFlow, title: String, integration: String) {
        self.flow = flow
        self.title = title
        self.integration = integration
    }
}
