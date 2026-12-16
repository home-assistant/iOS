import SFSafeSymbols
import Shared
import SwiftUI

/// One of the user's own dashboards, drawn with the app's controls in place of the web page,
/// under a navigation bar of the system's.
///
/// The view the frontend is on is the root of a navigation stack. Choosing another of the
/// dashboard's views moves the frontend to it, and the root follows; a tap that leads elsewhere
/// (a subview, another dashboard, a view of the home dashboard) pushes that screen over it.
struct NativeDashboardView<BarItems: ToolbarContent>: View {
    @ObservedObject private var viewModel: NativeHomeViewModel

    private let urlPath: String
    private let viewPath: String?
    /// What the tab this is shown in puts in its bar.
    private let barItems: BarItems

    init(
        viewModel: NativeHomeViewModel,
        urlPath: String,
        viewPath: String?,
        @ToolbarContentBuilder barItems: () -> BarItems
    ) {
        self.viewModel = viewModel
        self.urlPath = urlPath
        self.viewPath = viewPath
        self.barItems = barItems()
    }

    var body: some View {
        NavigationStack(path: viewModel.router.binding(\.path)) {
            NativeDashboardScreen(viewModel: viewModel, urlPath: urlPath, viewPath: viewPath, isRoot: true) {
                barItems
            }
            .navigationDestination(for: String.self) { route in
                NativeHomeDestinationView(viewModel: viewModel, route: route, isHomeRoot: false) {
                    barItems
                }
            }
        }
        .environmentObject(viewModel.context)
        // What was pushed belongs to the root it was pushed over: another root starts clean.
        .onAppear {
            viewModel.router.popToRoot()
        }
        .onChange(of: "\(urlPath)/\(viewPath ?? "")") { _ in
            viewModel.router.popToRoot()
        }
    }
}

#Preview {
    NativeDashboardView(
        viewModel: NativeHomeViewModel(server: ServerFixture.standard),
        urlPath: "lovelace",
        viewPath: nil
    ) {
        ToolbarItem(placement: .topBarTrailing) {
            Image(systemSymbol: .bell)
        }
    }
}
