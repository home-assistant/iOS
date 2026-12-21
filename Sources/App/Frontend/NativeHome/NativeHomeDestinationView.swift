import Shared
import SwiftUI

/// A screen pushed onto a native dashboard's stack by a tap: a view of the home dashboard, a view
/// of one of the user's own, or a page of the settings (updates, repairs, and the pages about the
/// home's areas, devices, entities, integrations, automations and the rest of its registries).
struct NativeHomeDestinationView<BarItems: ToolbarContent>: View {
    @ObservedObject private var viewModel: NativeHomeViewModel

    private let route: String
    /// Whether the page the screen was pushed over is the home dashboard, whose views can be edited.
    private let isHomeRoot: Bool
    /// Whether the screen has the page's menu. A sheet has not: the menu belongs to the page the
    /// sheet is over.
    private let showsMenu: Bool
    private let barItems: BarItems
    /// What this screen's bell is called as a transition source.
    @State private var notificationsSourceID = NativeHomeMenuItem.newNotificationsSourceID()

    init(
        viewModel: NativeHomeViewModel,
        route: String,
        isHomeRoot: Bool,
        showsMenu: Bool = true,
        @ToolbarContentBuilder barItems: () -> BarItems
    ) {
        self.viewModel = viewModel
        self.route = route
        self.isHomeRoot = isHomeRoot
        self.showsMenu = showsMenu
        self.barItems = barItems()
    }

    var body: some View {
        // A destination is built outside the stack's own modifiers, so it is given the context
        // itself.
        Group {
            if let page = NativeConfigPage(route: route) {
                // One of the settings' pages, drawn the way the app's settings are.
                switch page {
                case .updates:
                    DashboardUpdatesPage(host: viewModel)
                case .repairs:
                    DashboardRepairsPage(host: viewModel)
                case .areas:
                    DashboardAreasPage(host: viewModel)
                case let .area(areaId):
                    DashboardAreaPage(host: viewModel, areaId: areaId)
                case .devices:
                    DashboardDevicesPage(host: viewModel)
                case let .device(deviceId):
                    DashboardDevicePage(host: viewModel, deviceId: deviceId)
                case .entities:
                    DashboardEntitiesPage(host: viewModel)
                case .integrations:
                    DashboardIntegrationsPage(host: viewModel)
                case let .integration(domain):
                    DashboardIntegrationPage(host: viewModel, domain: domain)
                case .automations:
                    DashboardAutomationsPage(host: viewModel, kind: .automation)
                case .scenes:
                    DashboardAutomationsPage(host: viewModel, kind: .scene)
                case .scripts:
                    DashboardAutomationsPage(host: viewModel, kind: .script)
                case .helpers:
                    DashboardHelpersPage(host: viewModel)
                case .labels:
                    DashboardLabelsPage(host: viewModel)
                case .tags:
                    DashboardTagsPage(host: viewModel)
                case .people:
                    DashboardPeoplePage(host: viewModel)
                case .zones:
                    DashboardZonesPage(host: viewModel)
                case .users:
                    DashboardUsersPage(host: viewModel)
                }
            } else if let location = NativeHomePath.dashboardLocation(forRoute: route) {
                NativeDashboardScreen(
                    viewModel: viewModel,
                    urlPath: location.urlPath,
                    viewPath: location.viewPath,
                    isRoot: false
                ) {
                    barItems
                }
            } else {
                Group {
                    if let view = viewModel.view(atPath: route) {
                        DashboardViewScreen(view: view)
                            .navigationTitle(view.title ?? viewModel.title(forViewPath: route) ?? "")
                            .refreshable {
                                await viewModel.reload()
                            }
                    }
                }
                .dashboardBarStyle()
                .toolbar {
                    barItems
                    if showsMenu {
                        NativeHomeMenuItem(
                            viewModel: viewModel,
                            editTitle: isHomeRoot ? viewModel.editTitle(forViewPath: route) : nil,
                            onEdit: { viewModel.edit() },
                            notificationsSourceID: notificationsSourceID
                        )
                    }
                }
            }
        }
        .nativeHomeEnvironment(viewModel)
    }
}

#Preview {
    NavigationStack {
        NativeHomeDestinationView(
            viewModel: NativeHomeViewModel(server: ServerFixture.standard),
            route: "areas-living_room",
            isHomeRoot: true
        ) {
            ToolbarItem(placement: .topBarTrailing) {
                Image(systemSymbol: .bell)
            }
        }
    }
}
