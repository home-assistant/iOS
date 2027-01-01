import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// What a card's form asks the server for, without the pages of the form knowing whose host it is.
struct DashboardConfigServices {
    /// The people who can sign in, for a condition about who is looking.
    let users: @MainActor () async -> [ConfigUser]
    /// The form of an action to perform: which one, on what and with which data.
    let serviceForm: @MainActor (Binding<HADashboardValue>) -> AnyView
    /// What the pickers offer that the dashboard's context does not hold: the statistics, and the
    /// assistants where the host can ask for them.
    let selectorSources: @MainActor () async -> DashboardSelectorSources

    @MainActor
    init(host: some DashboardDashboardsHost) {
        self.users = {
            let users = await host.config(.users, ConfigUser.list(from:))
            return (users ?? []).filter { !$0.isSystemGenerated }
        }
        self.serviceForm = { value in
            AnyView(DashboardAutomationServiceForm(host: host, value: value, isReadOnly: false, keepsResponse: false))
        }
        self.selectorSources = {
            var sources = DashboardSelectorSources()
            if case let .success(ids) = await host.dashboards(.statisticIds(type: nil)) {
                sources.statistics = StatisticSummary.statistics(ids: ids, issues: nil)
            }
            if let host = host as? any DashboardVoiceHost, case let .success(answer) = await host.voice(.pipelines) {
                let list = AssistPipelineList(value: answer)
                sources.pipelines = list.pipelines
                sources.preferredPipelineId = list.preferredId
            }
            return sources
        }
    }
}
