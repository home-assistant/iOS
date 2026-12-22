import Shared
import SwiftUI

/// A page of the sidebar that is a web page and stays one, under the same bar as the pages the
/// app draws: a site the user put there, or the interface of an add-on.
struct NativeHomeWebPage<BarItems: ToolbarContent>: View {
    @ObservedObject private var viewModel: NativeHomeViewModel

    private let panel: DashboardWebPanel
    private let title: String
    private let barItems: BarItems
    /// What this screen's bell is called as a transition source.
    @State private var notificationsSourceID = NativeHomeMenuItem.newNotificationsSourceID()

    init(
        viewModel: NativeHomeViewModel,
        panel: DashboardWebPanel,
        title: String,
        @ToolbarContentBuilder barItems: () -> BarItems
    ) {
        self.viewModel = viewModel
        self.panel = panel
        self.title = title
        self.barItems = barItems()
    }

    var body: some View {
        // The router's stack, as a dashboard's: an area or a settings page a search opens over the
        // page is pushed on it.
        NavigationStack(path: viewModel.router.binding(\.path)) {
            viewModel.webFrame(for: panel.source)
                // The page is its own to lay out, down to the edge of the screen.
                .ignoresSafeArea(edges: .bottom)
                // Another page is another frame, with nothing kept of the one before.
                .id(panel)
                .background(FrontendColors.primaryBackgroundColor.color.ignoresSafeArea())
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
                .dashboardBarStyle()
                .toolbar {
                    barItems
                    NativeHomeMenuItem(
                        viewModel: viewModel,
                        editTitle: nil,
                        onEdit: {},
                        notificationsSourceID: notificationsSourceID
                    )
                }
                .navigationDestination(for: String.self) { route in
                    NativeHomeDestinationView(viewModel: viewModel, route: route, isHomeRoot: false) {
                        barItems
                    }
                }
        }
        .nativeHomeEnvironment(viewModel)
        // What was pushed belongs to the page it was pushed over: another page starts clean.
        .onAppear {
            viewModel.router.popToRoot()
        }
        .onChange(of: panel) { _ in
            viewModel.router.popToRoot()
        }
    }
}

#Preview {
    NativeHomeWebPage(
        viewModel: NativeHomeViewModel(server: ServerFixture.standard),
        panel: .webpage(url: "https://www.home-assistant.io"),
        title: "Home Assistant"
    ) {
        ToolbarItem(placement: .topBarTrailing) {
            Image(systemSymbol: .bell)
        }
    }
}
