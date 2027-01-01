import HADashboardUIKit
import SwiftUI

/// The page of one of the registries' slice's addresses: all the app needs to draw what a
/// ``RegistriesRoute`` reads from an address. It is pushed, or put in a sheet's stack, under the
/// system's bar.
public struct RegistriesRouteView<Host: DashboardRegistriesHost>: View {
    @Environment(\.dashboardAddIntegration) private var addIntegration
    @ObservedObject private var host: Host
    private let route: RegistriesRoute
    private let isPushed: Bool

    /// - Parameter isPushed: Whether the page is pushed on a stack, as the app's router does:
    ///   an editor then leaves by the stack's back button. `false` for the root of a sheet's
    ///   stack, where an editor draws its own close button.
    public init(route: RegistriesRoute, host: Host, isPushed: Bool = true) {
        self.route = route
        self.host = host
        self.isPushed = isPushed
    }

    public var body: some View {
        // Each page erased: one switch over this many generic pages is slow to type-check and
        // deep on the stack.
        if route.isEditor {
            page.environment(\.registriesIsPushed, isPushed)
        } else {
            page
        }
    }

    private var page: AnyView {
        switch route {
        case .areas:
            AnyView(RegistriesAreasPage(host: host))
        case let .area(areaId):
            AnyView(RegistriesAreaPage(host: host, areaId: areaId))
        case .labels:
            AnyView(RegistriesLabelsPage(host: host))
        case let .categories(scope):
            AnyView(RegistriesCategoriesPage(host: host, scope: scope))
        case .tags:
            AnyView(RegistriesTagsPage(host: host))
        case .people:
            AnyView(RegistriesPeoplePage(host: host))
        case let .person(personId):
            AnyView(RegistriesPeoplePage(host: host, personId: personId))
        case .zones:
            AnyView(RegistriesZonesPage(host: host))
        case .newZone:
            AnyView(RegistriesZonesPage(host: host, opening: .new))
        case let .newZoneAt(latitude, longitude):
            AnyView(RegistriesZonesPage(host: host, opening: .newAt(latitude: latitude, longitude: longitude)))
        case let .zone(entityId):
            AnyView(RegistriesZonesPage(host: host, opening: .zone(entityId: entityId)))
        case .users:
            AnyView(RegistriesUsersPage(host: host))
        case let .device(deviceId):
            AnyView(RegistriesDevicePage(host: host, deviceId: deviceId))
        case let .integration(domain):
            AnyView(RegistriesIntegrationPage(host: host, domain: domain))
        case let .addIntegration(domain, brand):
            if let addIntegration {
                addIntegration(
                    brand.map(DashboardAddIntegrationStart.brand)
                        ?? domain.map(DashboardAddIntegrationStart.domain) ?? .all,
                    isPushed: isPushed
                )
            } else if let domain {
                AnyView(DashboardDataEntryFlowPage(host: host, start: .config(handler: domain), isPushed: isPushed))
            } else {
                AnyView(EmptyView())
            }
        case .applicationCredentials:
            AnyView(RegistriesApplicationCredentialsPage(host: host))
        case let .addHelper(domain):
            AnyView(RegistriesHelpersAddPage(host: host, domain: domain, isPushed: isPushed))
        case let .entitySettings(entityId):
            AnyView(RegistriesEntitySettingsPage(host: host, entityId: entityId))
        case let .entityLabels(entityId):
            AnyView(RegistriesEntityLabelsPage(host: host, entityId: entityId))
        case let .entityVoice(entityId):
            AnyView(RegistriesEntityVoicePage(host: host, entityId: entityId))
        }
    }
}

#Preview {
    NavigationStack {
        RegistriesRouteView(route: .labels, host: DashboardRegistriesPreviewHost())
    }
}
