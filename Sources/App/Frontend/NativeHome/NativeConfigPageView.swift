import Shared
import SwiftUI

/// One of the settings' pages of the app's own table, as ``NativeSettingsPageView`` draws it.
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
        case .devices:
            AnyView(DashboardDevicesPage(host: viewModel))
        case .entities:
            AnyView(DashboardEntitiesPage(host: viewModel))
        case .integrations:
            AnyView(DashboardIntegrationsPage(host: viewModel))
        case .automations:
            AnyView(DashboardAutomationsPage(host: viewModel, kind: .automation))
        case let .automationsUsing(blueprint):
            AnyView(DashboardAutomationsPage(host: viewModel, kind: .automation, blueprint: blueprint))
        case .scenes:
            AnyView(DashboardAutomationsPage(host: viewModel, kind: .scene))
        case .scripts:
            AnyView(DashboardAutomationsPage(host: viewModel, kind: .script))
        case let .scriptsUsing(blueprint):
            AnyView(DashboardAutomationsPage(host: viewModel, kind: .script, blueprint: blueprint))
        case .helpers:
            AnyView(DashboardHelpersPage(host: viewModel))
        case .system:
            AnyView(DashboardSystemPage(host: viewModel))
        case .analytics:
            AnyView(DashboardAnalyticsPage(host: viewModel))
        case .about:
            AnyView(DashboardAboutPage(host: viewModel, appVersion: "\(AppConstants.version) (\(AppConstants.build))"))
        case .tools:
            AnyView(DashboardToolsPage(host: viewModel))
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
