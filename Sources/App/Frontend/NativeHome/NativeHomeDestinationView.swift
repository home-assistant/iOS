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
    /// Whether the screen is the root of a sheet rather than pushed on a stack.
    private let isSheetRoot: Bool
    /// What an editor starts with, for a new automation, script or scene made from something else.
    private let initialConfig: HADashboardValue?
    private let barItems: BarItems
    /// What this screen's bell is called as a transition source.
    @State private var notificationsSourceID = NativeHomeMenuItem.newNotificationsSourceID()

    init(
        viewModel: NativeHomeViewModel,
        route: String,
        isHomeRoot: Bool,
        showsMenu: Bool = true,
        isSheetRoot: Bool = false,
        initialConfig: HADashboardValue? = nil,
        @ToolbarContentBuilder barItems: () -> BarItems
    ) {
        self.viewModel = viewModel
        self.route = route
        self.isHomeRoot = isHomeRoot
        self.showsMenu = showsMenu
        self.isSheetRoot = isSheetRoot
        self.initialConfig = initialConfig
        self.barItems = barItems()
    }

    var body: some View {
        // A destination is built outside the stack's own modifiers, so it is given the context
        // itself.
        Group {
            if let page = NativeSettingsPage(route: route) {
                // One of the settings' pages, drawn the way the app's settings are.
                NativeSettingsPageView(
                    viewModel: viewModel,
                    page: page,
                    isPushed: !isSheetRoot,
                    initialConfig: initialConfig
                )
                .toolbar {
                    // At the root of a sheet, a page that draws no way out of its own is
                    // given the sheet's.
                    if isSheetRoot, page.needsTheSheetsWayOut {
                        barItems
                    }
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
                            .environment(
                                \.dashboardEditEntry,
                                isHomeRoot ? viewModel.editEntry(forViewPath: route) : nil
                            )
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
                            onEdit: { viewModel.edit(viewPath: route) },
                            notificationsSourceID: notificationsSourceID,
                            offersAdding: isHomeRoot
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
