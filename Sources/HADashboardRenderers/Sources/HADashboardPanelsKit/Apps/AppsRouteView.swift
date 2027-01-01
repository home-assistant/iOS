import HADashboardUIKit
import SwiftUI

/// The page of an Apps address (``AppsRoute``), to be pushed in a navigation stack: all the app
/// needs to draw this part of the settings.
public struct AppsRouteView<Host: DashboardAppsHost>: View {
    @ObservedObject private var host: Host
    private let route: AppsRoute

    public init(route: AppsRoute, host: Host) {
        self.route = route
        self.host = host
    }

    public var body: some View {
        // Each arm erased: a view that switches over many pages asks more of the main thread's
        // stack than a phone has.
        switch route.resolved(hasSupervisor: host.hasSupervisor) {
        case .installed:
            AnyView(DashboardAppsInstalledPage(host: host))
        case .available:
            AnyView(DashboardAppStorePage(host: host))
        case let .addRepository(url):
            AnyView(DashboardAppStorePage(host: host, repositoryURL: url))
        case .repositories:
            AnyView(DashboardAppRepositoriesPage(host: host))
        case .registries:
            AnyView(DashboardAppRegistriesPage(host: host))
        case .info:
            AnyView(DashboardAppsInfoPage(host: host))
        case let .appOfRepository(slug, url):
            AnyView(DashboardAppPage(host: host, slug: slug, repositoryURL: url))
        case let .app(slug, .info, isFromStore), let .app(slug, .unknown, isFromStore):
            AnyView(DashboardAppPage(host: host, slug: slug, isFromStore: isFromStore))
        case let .app(slug, .documentation, _):
            AnyView(DashboardAppDocumentationPage(host: host, slug: slug))
        case let .app(slug, .configuration, _):
            AnyView(DashboardAppConfigurationPage(host: host, slug: slug))
        case .app:
            // An app's log is not drawn here (``AppsRoute/hasPage``): the host says so.
            AnyView(DashboardAppsUnavailableView(host: host, route: route))
        }
    }
}

#Preview {
    let host = DashboardAppsPreviewFixtures.host()
    return NavigationStack {
        AppsRouteView(route: .installed, host: host)
    }
    .appsDestination(host: host)
    .environmentObject(host.context)
}
