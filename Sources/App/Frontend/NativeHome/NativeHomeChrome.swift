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
    /// The launch screen the pages take over from: the app's, or one a test hands in.
    var launchSplash: LaunchSplashOverlayState = .shared
    @ObservedObject private var configuration = NativeHomeConfiguration.shared
    /// What the dashboards' cards and badges are transition sources in, for the sheets they open.
    @Namespace private var transitionNamespace

    /// What the pages say under their title while the server is out of reach, where the
    /// experiment's configuration says it there.
    private var disconnectedSubtitle: String? {
        guard configuration.disconnectedStyle == .subtitle, viewModel.connectionStatus == .disconnected else {
            return nil
        }
        return L10n.NativeHome.Connection.Lost.subtitle
    }

    /// Whether this copy is the one to present from: the tabs' unless they are covered.
    private var presents: Bool {
        level != .tabs(isCovered: true)
    }

    func body(content: Content) -> some View {
        content
            .environment(\.dashboardTransitionNamespace, transitionNamespace)
            .environment(\.dashboardStatusMessage, viewModel.statusMessage)
            // Word that the server is out of reach, under every page's title.
            .environment(\.dashboardBarSubtitle, disconnectedSubtitle)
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
                NativeHomeSheetView(
                    viewModel: viewModel,
                    sheet: sheet,
                    sourceNamespace: viewModel.router.cardNamespace(in: transitionNamespace)
                )
            }
            // Word that the server is out of reach, above the pages and their bars.
            .modifier(NativeHomeConnectionBannerModifier(viewModel: viewModel))
            .modifier(TabsOnly(
                viewModel: viewModel,
                configuration: configuration,
                isTabs: level != .cover,
                hasSomethingToShow: viewModel.hasSomethingToShow,
                launchSplash: launchSplash
            ))
    }
}

private extension NativeHomeChrome {
    /// What is the tabs' alone, however many copies of the chrome there are: the experiment's
    /// configuration, clearing up on a link, and following the server.
    struct TabsOnly: ViewModifier {
        let viewModel: NativeHomeViewModel
        @ObservedObject var configuration: NativeHomeConfiguration
        let isTabs: Bool
        /// Whether the pages have the home to draw, or word that the server is out of reach.
        let hasSomethingToShow: Bool
        let launchSplash: LaunchSplashOverlayState

        func body(content: Content) -> some View {
            if isTabs {
                content
                    // The launch screen stays up until the home is drawn, saved or fresh: the
                    // app's own pages have nothing of their own to show while they wait.
                    .onAppear {
                        fadeOutLaunchSplash(ifShowing: hasSomethingToShow)
                    }
                    .onChange(of: hasSomethingToShow) { hasSomethingToShow in
                        fadeOutLaunchSplash(ifShowing: hasSomethingToShow)
                    }
                    // The experiment's configuration, from the debug menu.
                    .sheet(isPresented: $configuration.isPresented) {
                        NativeHomeConfigurationSheet()
                    }
                    // A link or a notification that takes the app somewhere clears what is over
                    // the pages.
                    .dismissesOnAppNavigation {
                        viewModel.router.dismissAll()
                    }
                    // A touch going down readies the haptics, so that the tap it may be is felt as
                    // it ends: once for the window, which the sheets over the pages share.
                    .haPreparesHapticsOnTouch()
                    // The server is followed from the moment the pages are on screen, whichever
                    // tab the app opens on.
                    .task {
                        await viewModel.start()
                    }
            } else {
                content
            }
        }

        private func fadeOutLaunchSplash(ifShowing hasSomethingToShow: Bool) {
            if hasSomethingToShow {
                launchSplash.fadeOut()
            }
        }
    }
}

#Preview {
    Color.clear
        .modifier(NativeHomeChrome(viewModel: NativeHomeViewModel(server: ServerFixture.standard)))
}
