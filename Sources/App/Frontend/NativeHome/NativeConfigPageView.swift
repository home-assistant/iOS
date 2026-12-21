import Shared
import SwiftUI

/// One of the settings' pages the app draws, for the native home's stack, the app's settings and the
/// rows of a page that lead to another.
struct NativeConfigPageView: View {
    @ObservedObject var viewModel: NativeHomeViewModel
    let page: NativeConfigPage

    var body: some View {
        // Each page behind its own erased view: one switch over every page as one view type is a
        // value so large that building it overflows the stack of a device's main thread.
        pageView
    }

    private var pageView: AnyView {
        switch page {
        case .updates:
            AnyView(DashboardUpdatesPage(host: viewModel))
        case .repairs:
            AnyView(DashboardRepairsPage(host: viewModel))
        case .areas:
            AnyView(DashboardAreasPage(host: viewModel))
        case let .area(areaId):
            AnyView(DashboardAreaPage(host: viewModel, areaId: areaId))
        case .devices:
            AnyView(DashboardDevicesPage(host: viewModel))
        case let .device(deviceId):
            AnyView(DashboardDevicePage(host: viewModel, deviceId: deviceId))
        case .entities:
            AnyView(DashboardEntitiesPage(host: viewModel))
        case .integrations:
            AnyView(DashboardIntegrationsPage(host: viewModel))
        case let .integration(domain):
            AnyView(DashboardIntegrationPage(host: viewModel, domain: domain))
        case .automations:
            AnyView(DashboardAutomationsPage(host: viewModel, kind: .automation))
        case .scenes:
            AnyView(DashboardAutomationsPage(host: viewModel, kind: .scene))
        case .scripts:
            AnyView(DashboardAutomationsPage(host: viewModel, kind: .script))
        case .helpers:
            AnyView(DashboardHelpersPage(host: viewModel))
        case .labels:
            AnyView(DashboardLabelsPage(host: viewModel))
        case .tags:
            AnyView(DashboardTagsPage(host: viewModel))
        case .people:
            AnyView(DashboardPeoplePage(host: viewModel))
        case .zones:
            AnyView(DashboardZonesPage(host: viewModel))
        case .users:
            AnyView(DashboardUsersPage(host: viewModel))
        case .system:
            AnyView(DashboardSystemPage(host: viewModel))
        case .general:
            AnyView(DashboardGeneralPage(host: viewModel))
        case .logs:
            AnyView(DashboardLogsPage(host: viewModel))
        case .network:
            AnyView(DashboardNetworkPage(host: viewModel))
        case .storage:
            AnyView(DashboardStoragePage(host: viewModel))
        case .hardware:
            AnyView(DashboardHardwarePage(host: viewModel))
        case .backups:
            AnyView(DashboardBackupsPage(host: viewModel))
        case .analytics:
            AnyView(DashboardAnalyticsPage(host: viewModel))
        case .about:
            AnyView(DashboardAboutPage(host: viewModel, appVersion: "\(AppConstants.version) (\(AppConstants.build))"))
        case .voiceAssistants:
            AnyView(DashboardVoiceAssistantsPage(host: viewModel))
        case .dashboards:
            AnyView(DashboardDashboardsPage(host: viewModel))
        case .energy:
            AnyView(DashboardEnergyConfigurationPage(host: viewModel))
        case .tools:
            AnyView(DashboardToolsPage(host: viewModel))
        case .toolsStates:
            AnyView(DashboardStatesToolPage(host: viewModel))
        case .toolsActions:
            AnyView(DashboardActionsToolPage(host: viewModel))
        case .toolsTemplate:
            AnyView(DashboardTemplateToolPage(host: viewModel))
        case .toolsEvents:
            AnyView(DashboardEventsToolPage(host: viewModel))
        case .toolsStatistics:
            AnyView(DashboardStatisticsToolPage(host: viewModel))
        case .toolsYAML:
            AnyView(DashboardYAMLToolPage(host: viewModel))
        case .toolsAssist:
            AnyView(DashboardAssistToolPage(host: viewModel))
        }
    }
}

#Preview {
    NavigationStack {
        NativeConfigPageView(viewModel: NativeHomeViewModel(server: ServerFixture.standard), page: .system)
    }
}
