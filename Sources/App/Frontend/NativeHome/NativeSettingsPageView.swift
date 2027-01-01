import Shared
import SwiftUI

/// One of the settings' pages the app draws, for the native home's stack, the app's settings and the
/// rows of a page that lead to another: a registries', a system's or a dashboards' page, an editor
/// of the automations', a voice assistants' page, an integration's panel, an Apps or a Marketplace page as the kit
/// draws its address, or one of the app's own table.
struct NativeSettingsPageView: View {
    @ObservedObject var viewModel: NativeHomeViewModel
    let page: NativeSettingsPage
    /// Whether the page is pushed on a stack. At the root of a sheet it is not, and an
    /// editor draws its own way out there.
    var isPushed = true
    /// What a new automation, script or scene starts with in its editor, which its address does not say.
    var initialConfig: HADashboardValue?

    var body: some View {
        switch page {
        case let .registries(route):
            RegistriesRouteView(route: route, host: viewModel, isPushed: isPushed)
        case .system(.systemInformation):
            // The system information is a sheet over the repairs, as the frontend's dialog is.
            NativeSystemInformationView(viewModel: viewModel)
        case let .system(route):
            SystemPagesRouteView(route: route, host: viewModel)
        case let .automations(route):
            AutomationsRouteView(route: route, host: viewModel, initialConfig: initialConfig, isPushed: isPushed)
        case let .voice(route):
            VoiceRouteView(route: route, host: viewModel)
        case let .config(page):
            NativeConfigPageView(viewModel: viewModel, page: page)
        case let .dashboards(route):
            DashboardsRouteView(route: route, host: viewModel)
        case let .integrations(route):
            IntegrationsRouteView(route: route, host: viewModel)
        case let .apps(route):
            AppsRouteView(route: route, host: viewModel)
        case let .marketplace(route):
            MarketplaceRouteView(route: route, host: viewModel)
        }
    }
}

#Preview {
    NavigationStack {
        NativeSettingsPageView(
            viewModel: NativeHomeViewModel(server: ServerFixture.standard),
            page: .registries(.labels)
        )
    }
}
