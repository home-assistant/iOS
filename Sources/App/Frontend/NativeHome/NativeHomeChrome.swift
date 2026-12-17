import Shared
import SwiftUI

/// What the app's own pages present over themselves, whichever is on screen: an entity's details,
/// an area in a sheet, the server's notifications, Assist, the alerts. It goes over the tabs, once,
/// so that what a tab's own button asks for (search, the bell) has somewhere to show from any tab.
struct NativeHomeChrome: ViewModifier {
    @ObservedObject var viewModel: NativeHomeViewModel
    @ObservedObject private var configuration = NativeHomeConfiguration.shared
    /// What the dashboards' cards and badges are transition sources in, for the sheets they open.
    @Namespace private var transitionNamespace

    func body(content: Content) -> some View {
        content
            .environment(\.dashboardTransitionNamespace, transitionNamespace)
            .environment(\.dashboardStatusMessage, viewModel.statusMessage)
            // What a tap presents over the dashboard.
            .modifier(NativeHomePresentations(
                viewModel: viewModel,
                transitionNamespace: transitionNamespace,
                isInSheet: false
            ))
            // An area of the home, out of its tile on the overview.
            .sheet(item: viewModel.router.binding(\.areaSheet)) { sheet in
                NativeHomeSheetView(viewModel: viewModel, sheet: sheet, sourceNamespace: transitionNamespace)
            }
            // The experiment's configuration, from the debug menu.
            .sheet(isPresented: $configuration.isPresented) {
                NativeHomeConfigurationSheet()
            }
            // A link or a notification that takes the app somewhere clears what is over the pages.
            .dismissesOnAppNavigation {
                viewModel.router.dismissAll()
            }
            // The server is followed from the moment the pages are on screen, whichever tab the
            // app opens on.
            .task {
                await viewModel.start()
            }
    }
}

#Preview {
    Color.clear
        .modifier(NativeHomeChrome(viewModel: NativeHomeViewModel(server: ServerFixture.standard)))
}
