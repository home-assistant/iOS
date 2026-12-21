import Shared
import SwiftUI

/// One of the settings' pages the app draws, for the native home's stack, the app's settings and the
/// rows of a page that lead to another.
struct NativeConfigPageView: View {
    @ObservedObject var viewModel: NativeHomeViewModel
    let page: NativeConfigPage

    var body: some View {
        switch page {
        case .updates:
            DashboardUpdatesPage(host: viewModel)
        case .repairs:
            DashboardRepairsPage(host: viewModel)
        case .discoveredDevices:
            DashboardDiscoveredDevicesPage(host: viewModel)
        case .system:
            DashboardSystemPage(host: viewModel)
        case .general:
            DashboardGeneralPage(host: viewModel)
        case .logs:
            DashboardLogsPage(host: viewModel)
        case .network:
            DashboardNetworkPage(host: viewModel)
        case .storage:
            DashboardStoragePage(host: viewModel)
        case .hardware:
            DashboardHardwarePage(host: viewModel)
        case .backups:
            DashboardBackupsPage(host: viewModel)
        case .analytics:
            DashboardAnalyticsPage(host: viewModel)
        case .about:
            DashboardAboutPage(host: viewModel, appVersion: "\(AppConstants.version) (\(AppConstants.build))")
        case .voiceAssistants:
            DashboardVoiceAssistantsPage(host: viewModel)
        case .dashboards:
            DashboardDashboardsPage(host: viewModel)
        case .energy:
            DashboardEnergyConfigurationPage(host: viewModel)
        case .tools:
            DashboardToolsPage(host: viewModel)
        case .toolsStates:
            DashboardStatesToolPage(host: viewModel)
        case .toolsActions:
            DashboardActionsToolPage(host: viewModel)
        case .toolsTemplate:
            DashboardTemplateToolPage(host: viewModel)
        case .toolsEvents:
            DashboardEventsToolPage(host: viewModel)
        case .toolsStatistics:
            DashboardStatisticsToolPage(host: viewModel)
        case .toolsYAML:
            DashboardYAMLToolPage(host: viewModel)
        case .toolsAssist:
            DashboardAssistToolPage(host: viewModel)
        }
    }
}

#Preview {
    NavigationStack {
        NativeConfigPageView(viewModel: NativeHomeViewModel(server: ServerFixture.standard), page: .system)
    }
}
