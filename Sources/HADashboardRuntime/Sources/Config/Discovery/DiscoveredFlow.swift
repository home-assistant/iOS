import Foundation

/// A device an integration discovered, waiting in a config flow to be set up
/// (`DataEntryFlowProgress` of `config_entries/flow/progress`).
public struct DiscoveredFlow: Identifiable, Equatable, Sendable {
    public var id: String {
        flowId
    }

    public let flowId: String
    /// The integration that discovered it.
    public let handler: String
    public let source: ConfigFlowDiscoverySource
    /// What tells the device apart, without which it cannot be ignored.
    public let uniqueId: String?
    /// The words its title is made of ("name", "host").
    public let titlePlaceholders: [String: String]
    /// The device's own page, when it has one.
    public let configurationURL: URL?

    public init(
        flowId: String,
        handler: String,
        source: ConfigFlowDiscoverySource,
        uniqueId: String? = nil,
        titlePlaceholders: [String: String] = [:],
        configurationURL: URL? = nil
    ) {
        self.flowId = flowId
        self.handler = handler
        self.source = source
        self.uniqueId = uniqueId
        self.titlePlaceholders = titlePlaceholders
        self.configurationURL = configurationURL
    }

    /// Reads a flow as the server sends it; `nil` for one that is not a discovery.
    public init?(value: HADashboardValue) {
        guard let flowId = value["flow_id"]?.stringValue, let handler = value["handler"]?.stringValue else {
            return nil
        }
        let context = value["context"]
        let source = ConfigFlowDiscoverySource(source: context?["source"]?.stringValue)
        guard source.isDiscovery else {
            return nil
        }
        var placeholders: [String: String] = [:]
        for (key, placeholder) in context?["title_placeholders"]?.objectValue ?? [:] {
            placeholders[key] = placeholder.stringValue ?? placeholder.doubleValue.map { "\($0)" }
        }
        let url = context?["configuration_url"]?.stringValue.flatMap(URL.init(string:))
        self.init(
            flowId: flowId,
            handler: handler,
            source: source,
            uniqueId: context?["unique_id"]?.stringValue,
            titlePlaceholders: placeholders,
            configurationURL: url.flatMap { ["http", "https"].contains($0.scheme?.lowercased() ?? "") ? $0 : nil }
        )
    }

    /// Whether it can be ignored: a discovery that says which device it is.
    public var canBeIgnored: Bool {
        uniqueId != nil
    }
}
