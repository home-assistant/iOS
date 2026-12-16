import Shared
import SwiftUI

/// A screen pushed onto a native dashboard's stack by a tap: a view of the home dashboard, or a
/// view of one of the user's own.
struct NativeHomeDestinationView<BarItems: ToolbarContent>: View {
    @ObservedObject private var viewModel: NativeHomeViewModel

    private let route: String
    /// Whether the frontend underneath is on the home dashboard, whose editors it then has.
    private let isHomeRoot: Bool
    /// Whether the screen has the page's menu. A sheet has not: what the menu opens (search,
    /// Assist, an editor) opens on the page the sheet is over.
    private let showsMenu: Bool
    private let barItems: BarItems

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
            if let location = NativeHomePath.dashboardLocation(forRoute: route) {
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
                .nativeHomeBarStyle()
                .toolbar {
                    barItems
                    if showsMenu {
                        NativeHomeMenuItem(
                            viewModel: viewModel,
                            editTitle: isHomeRoot ? viewModel.editTitle(forViewPath: route) : nil,
                            onEdit: { viewModel.edit() }
                        )
                    }
                }
            }
        }
        .environmentObject(viewModel.context)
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
