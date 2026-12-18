import Foundation

/// The devices the integrations discovered, as the integrations page lists them under
/// "Discovered" (`ha-config-integrations-dashboard`): each by its flow's title, in the order of
/// their titles.
public struct DiscoveredDevicesPage: Equatable, Sendable {
    public let rows: [DiscoveredDeviceRow]

    /// - Parameters:
    ///   - translations: the integrations' `config` words, by their key.
    ///   - integrationName: what an integration is called.
    public init(
        flows: [DiscoveredFlow],
        translations: [String: String],
        integrationName: (String) -> String
    ) {
        self.rows = flows.map { flow in
            DiscoveredDeviceRow(
                flow: flow,
                title: Self.title(of: flow, translations: translations, integrationName: integrationName),
                integration: integrationName(flow.handler)
            )
        }
        .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }

    /// `localizeConfigFlowTitle`: the integration's flow title with the placeholders put in, or
    /// the device's name, or the integration's.
    public static func title(
        of flow: DiscoveredFlow,
        translations: [String: String],
        integrationName: (String) -> String
    ) -> String {
        guard !flow.titlePlaceholders.isEmpty else {
            return integrationName(flow.handler)
        }
        if var title = translations["component.\(flow.handler).config.flow_title"], !title.isEmpty {
            for (name, value) in flow.titlePlaceholders {
                title = title.replacingOccurrences(of: "{\(name)}", with: value)
            }
            return title
        }
        return flow.titlePlaceholders["name"] ?? integrationName(flow.handler)
    }
}
