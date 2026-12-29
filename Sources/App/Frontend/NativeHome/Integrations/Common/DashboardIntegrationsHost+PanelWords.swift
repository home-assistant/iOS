import HADashboardPanelsKit

extension DashboardIntegrationsHost {
    /// What an integration calls the settings of its own panel, by key
    /// (`component.<domain>.config_panel.…`): the frontend's `loadBackendTranslation("config_panel")`.
    /// None when the server has no words for them.
    func panelWords(of domain: String) async -> [String: String] {
        guard case let .success(answer) = await dataEntryFlow(
            .translations(category: .configPanel, integrations: [domain])
        ) else {
            return [:]
        }
        return (answer["resources"]?.objectValue ?? [:]).compactMapValues(\.stringValue)
    }
}
