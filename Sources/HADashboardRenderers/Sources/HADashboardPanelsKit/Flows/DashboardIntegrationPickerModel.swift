import HADashboardUIKit
import SwiftUI

/// What the "Add integration" and "Create helper" lists are read from: what every integration is
/// called and how it is set up (`integration/descriptions`, with the translated names), and which
/// ones the server sets up with a flow (`config_entries/flow_handlers`).
@MainActor
final class DashboardIntegrationPickerModel: ObservableObject {
    @Published private(set) var descriptions: IntegrationDescriptions?
    @Published private(set) var flowHandlers: Set<String> = []
    @Published private(set) var hasFailed = false

    func load(
        _ type: ConfigFlowHandlerType,
        send: (DataEntryFlowServerRequest) async -> Result<HADashboardValue, DashboardPanelError>
    ) async {
        guard case let .success(value) = await send(.integrationDescriptions) else {
            hasFailed = descriptions == nil
            return
        }
        var translations: [String: String] = [:]
        let translated = IntegrationDescriptions.translatedDomains(value)
        if !translated.isEmpty,
           case let .success(words) = await send(.translations(category: .title, integrations: translated)) {
            translations = (words["resources"]?.objectValue ?? words.objectValue ?? [:]).compactMapValues(\.stringValue)
        }
        if case let .success(handlers) = await send(.flowHandlers(type: type)) {
            flowHandlers = Set(handlers.stringArrayValue ?? [])
        }
        descriptions = IntegrationDescriptions(value, translations: translations)
        hasFailed = false
    }

    /// Whether an integration is set up with a flow.
    func hasFlow(_ integration: IntegrationDescription) -> Bool {
        integration.hasConfigFlow || flowHandlers.contains(integration.domain)
    }
}
