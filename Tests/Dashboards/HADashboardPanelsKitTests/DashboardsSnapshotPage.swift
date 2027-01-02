import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI

/// The pages and sheets of the dashboards slice in the states the snapshot tests draw them, on the
/// fixture host.
enum DashboardsSnapshotPage: String, CaseIterable {
    /// The dashboards' settings as an administrator sees them.
    case management
    /// A new dashboard's details, with what a map suggests.
    case detailNew = "detail-new"
    /// A user's dashboard being changed.
    case detailEdit = "detail-edit"
    /// A dashboard written in YAML, which is only told about.
    case detailYAML = "detail-yaml"
    /// A built-in panel being changed.
    case panelDetail = "panel-detail"
    /// What a new dashboard can start as.
    case newDashboard = "new-dashboard"
    case resources
    /// No resources at all.
    case resourcesEmpty = "resources-empty"
    case resourceNew = "resource-new"
    /// A deprecated resource being changed, which keeps its type on offer.
    case resourceEdit = "resource-edit"
    case takeControl = "take-control"
    case takeControlYAML = "take-control-yaml"
    /// The energy configuration's electricity tab.
    case energyElectricity = "energy-electricity"
    /// Its gas tab, with what is wrong with the gas source.
    case energyGas = "energy-gas"
    /// Its heat tab, with nothing set up.
    case energyHeat = "energy-heat"
    /// A new solar source.
    case energySolarNew = "energy-solar-new"
    /// The grid connection being changed, by its address.
    case energyGridEdit = "energy-grid-edit"
    /// The battery being changed, measured in total.
    case energyBattery = "energy-battery"
    /// A fixed cost being changed.
    case energyFixedCost = "energy-fixed-cost"
    /// Meters that are not in the energy dashboard yet, one of them dismissed.
    case energySuggestions = "energy-suggestions"
    /// Which cards the energy dashboard shows.
    case energyCustomize = "energy-customize"
    /// The first step of the energy dashboard's set-up.
    case energySetup = "energy-setup"
    /// The sidebar being customised.
    case sidebar
    /// The first step of setting up the authenticator app.
    case mfaSetup = "mfa-setup"
    /// A My link the frontend does not know.
    case myLinkNotSupported = "my-link-not-supported"
    /// A My link to a page of an integration that is not set up.
    case myLinkNoComponent = "my-link-no-component"

    /// Taller than a phone where an editor is long, so the whole of it is drawn.
    @MainActor var size: CGSize {
        self == .energyBattery || self == .energyGridEdit
            ? CGSize(width: 402, height: 1500)
            : PanelSnapshotRenderer.phone
    }

    @MainActor
    func view() -> some View {
        let host = DashboardPanelsPreviewHost(
            context: self == .energySuggestions ? EnergyMeterFixtures.context : DashboardConfigPreviewFixtures.context
        )
        // The first release with heat and fixed costs.
        host.systemServer.version = "2027.1.0"
        if self == .energySuggestions {
            host.dashboardsServer.statisticIds = EnergyMeterFixtures.statisticIds
        }
        if self == .energyCustomize {
            host.dashboardsServer.systemData["energy"] = ["hidden_cards": ["overview.energy-sources-table"]]
        }
        if self == .resourcesEmpty {
            host.dashboardsServer.resources = []
        }
        if self == .sidebar {
            host.dashboardsServer.userData["sidebar"] = ["panelOrder": ["map", "energy"], "hiddenPanels": ["todo"]]
        }
        if self == .energySetup {
            host.dashboardsServer.energyPreferences = ["energy_sources": [], "device_consumption": []]
            host.dashboardsServer.energyValidation = [:]
        }
        let dashboards = ManagedDashboard.items(
            dashboards: .array(host.dashboardsServer.dashboards),
            panels: .object(host.dashboardsServer.panels),
            defaultPanel: "home"
        )
        return content(host: host, dashboards: dashboards)
            .environmentObject(host.context)
    }

    // One arm a state.
    @MainActor @ViewBuilder
    private func content(host: DashboardPanelsPreviewHost, dashboards: [ManagedDashboard]) -> some View {
        let rooms = dashboards.first { $0.urlPath == "lovelace-rooms" }
        let wall = dashboards.first { $0.urlPath == "wall-tablet" }
        let light = dashboards.first { $0.urlPath == "light" }
        switch self {
        case .management:
            NavigationStack {
                DashboardsManagementPage(host: host)
            }
        case .detailNew:
            DashboardDetailSheet(
                host: host,
                request: DashboardDetailRequest(option: .map, config: ["strategy": ["type": "map"]], mapTitle: "Map"),
                taken: ["map", "dashboard-map"],
                onDelete: { _ in },
                onChange: {}
            )
        case .detailEdit:
            if let rooms {
                DashboardDetailSheet(
                    host: host,
                    request: DashboardDetailRequest(dashboard: rooms),
                    taken: [],
                    onDelete: { _ in },
                    onChange: {}
                )
            }
        case .detailYAML:
            if let wall {
                DashboardDetailSheet(
                    host: host,
                    request: DashboardDetailRequest(dashboard: wall),
                    taken: [],
                    onDelete: { _ in },
                    onChange: {}
                )
            }
        case .panelDetail:
            if let light {
                DashboardPanelDetailSheet(host: host, dashboard: light, title: "Lights", onChange: {})
            }
        case .newDashboard:
            DashboardNewDashboardSheet(mapTitle: "Map") { _, _ in }
        case .resources, .resourcesEmpty:
            NavigationStack {
                DashboardResourcesPage(host: host)
            }
        case .resourceNew:
            DashboardResourceDetailSheet(host: host, resource: nil, onChange: {})
        case .resourceEdit:
            DashboardResourceDetailSheet(
                host: host,
                resource: DashboardResource(id: "c3", type: .js, url: "/local/legacy-card.js"),
                onChange: {}
            )
        case .takeControl:
            DashboardTakeControlSheet(host: host, urlPath: "map", generated: ["views": []])
        case .takeControlYAML:
            DashboardTakeControlSheet(host: host, urlPath: "wall-tablet", mode: .yaml, generated: ["views": []])
        case .energyElectricity, .energySuggestions:
            NavigationStack {
                DashboardEnergyConfigPage(host: host)
            }
        case .energyGas:
            NavigationStack {
                DashboardEnergyConfigPage(host: host, route: EnergyConfigRoute(tab: .gas))
            }
        case .energyHeat:
            NavigationStack {
                DashboardEnergyConfigPage(host: host, route: EnergyConfigRoute(tab: .heat))
            }
        case .energySolarNew:
            NavigationStack {
                DashboardsRouteView(route: .energy(EnergyConfigRoute(
                    tab: .electricity,
                    editor: .init(kind: .solar, key: EnergyConfigRoute.newKey)
                )), host: host)
            }
        case .energyGridEdit:
            NavigationStack {
                DashboardEnergyConfigPage(host: host, route: EnergyConfigRoute(
                    tab: .electricity,
                    editor: .init(kind: .grid, key: "nativedemo:grid_import")
                ))
            }
        case .energyBattery:
            NavigationStack {
                DashboardEnergyConfigPage(host: host, route: EnergyConfigRoute(
                    tab: .electricity,
                    editor: .init(kind: .battery, key: "nativedemo:battery_discharge")
                ))
            }
        case .energyFixedCost:
            NavigationStack {
                DashboardEnergyConfigPage(host: host, route: EnergyConfigRoute(
                    tab: .electricity,
                    editor: .init(kind: .fixedCost, key: "standing")
                ))
            }
        case .energyCustomize:
            DashboardEnergyCustomizeSheet(
                host: host,
                preferences: EnergyDashboardPreferences(value: .object(DashboardsPreviewFixtures.energyPreferences)),
                onSaved: {}
            )
        case .energySetup:
            NavigationStack {
                DashboardEnergySetupWizard(host: host) {}
            }
        case .sidebar:
            DashboardSidebarEditorSheet(host: host)
        case .mfaSetup:
            DashboardMFASetupSheet(
                host: host,
                moduleId: "totp",
                words: MFASetupWords(translations: DashboardsPreviewFixtures.mfaTranslations)
            )
        case .myLinkNotSupported:
            NavigationStack {
                DashboardMyLinkPage(host: host, link: MyLink(key: "nope"))
            }
        case .myLinkNoComponent:
            NavigationStack {
                DashboardMyLinkPage(host: host, link: MyLink(key: "config_zha"))
            }
        }
    }
}
