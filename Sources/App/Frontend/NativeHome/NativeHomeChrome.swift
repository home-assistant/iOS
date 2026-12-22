import Shared
import SwiftUI

/// What the app's own pages present over themselves, whichever is on screen: an entity's details,
/// an area in a sheet, the server's notifications, Assist, the alerts. It goes over the tabs, once,
/// so that what a tab's own button asks for (search, the bell) has somewhere to show from any tab.
///
/// A page shown over the tabs (one opened from the More tab's list) carries a copy of its own,
/// since a sheet presents from the screen on top: the tabs' copy stands down while it is covered.
struct NativeHomeChrome: ViewModifier {
    /// Where a copy of the chrome is.
    enum Level: Equatable {
        /// Over the tabs. `isCovered` while a page is shown over them.
        case tabs(isCovered: Bool)
        /// Over a page that is shown over the tabs.
        case cover
    }

    @ObservedObject var viewModel: NativeHomeViewModel
    var level: Level = .tabs(isCovered: false)
    @ObservedObject private var configuration = NativeHomeConfiguration.shared
    /// What the dashboards' cards and badges are transition sources in, for the sheets they open.
    @Namespace private var transitionNamespace

    /// Whether this copy is the one to present from: the tabs' unless they are covered.
    private var presents: Bool {
        level != .tabs(isCovered: true)
    }

    func body(content: Content) -> some View {
        content
            .environment(\.dashboardTransitionNamespace, transitionNamespace)
            .environment(\.dashboardStatusMessage, viewModel.statusMessage)
            // What a tap presents over the dashboard.
            .modifier(NativeHomePresentations(
                viewModel: viewModel,
                transitionNamespace: transitionNamespace,
                isOnTop: presents && viewModel.router.areaSheet == nil && !viewModel.router.isShowingMapOverview
                    && !viewModel.router.isCoveredBySettings
            ))
            // An area of the home, out of its tile on the overview.
            .sheet(item: Binding(
                get: { presents ? viewModel.router.areaSheet : nil },
                set: { viewModel.router.areaSheet = $0 }
            )) { sheet in
                NativeHomeSheetView(viewModel: viewModel, sheet: sheet, sourceNamespace: transitionNamespace)
            }
            .modifier(TabsOnly(viewModel: viewModel, configuration: configuration, isTabs: level != .cover))
    }
}

private extension NativeHomeChrome {
    /// What is the tabs' alone, however many copies of the chrome there are: the experiment's
    /// configuration, clearing up on a link, and following the server.
    struct TabsOnly: ViewModifier {
        let viewModel: NativeHomeViewModel
        @ObservedObject var configuration: NativeHomeConfiguration
        let isTabs: Bool

        func body(content: Content) -> some View {
            if isTabs {
                content
                    // The experiment's configuration, from the debug menu.
                    .sheet(isPresented: $configuration.isPresented) {
                        NativeHomeConfigurationSheet()
                    }
                    // A link or a notification that takes the app somewhere clears what is over
                    // the pages.
                    .dismissesOnAppNavigation {
                        viewModel.router.dismissAll()
                    }
                    // The server is followed from the moment the pages are on screen, whichever
                    // tab the app opens on.
                    .task {
                        await viewModel.start()
                    }
            } else {
                content
            }
        }
    }
}

#Preview {
    Color.clear
        .modifier(NativeHomeChrome(viewModel: NativeHomeViewModel(server: ServerFixture.standard)))
}
