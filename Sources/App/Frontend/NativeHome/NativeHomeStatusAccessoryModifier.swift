import HADashboardPanelsKit
import Shared
import SwiftUI

/// Puts what the app's own pages have to say about their server over the tab bar, for as long as
/// there is something: how its startup is going, or that it is out of reach where the
/// experiment's configuration says it there. The startup's details open from it, in a sheet.
///
/// Where there is no bar to put it over, it goes above the page: over a page that covers the tabs,
/// and on iOS 26.0, whose bar cannot have an accessory for only as long as there is something in it.
@available(iOS 26.0, *)
struct NativeHomeStatusAccessoryModifier: ViewModifier {
    @ObservedObject var viewModel: NativeHomeViewModel
    /// Over the tabs, or over a page that covers them.
    var level: NativeHomeChrome.Level = .tabs(isCovered: false)
    /// Whether the system's tab bar can have an accessory come and go, or as a test says.
    var hasTabBarAccessory = Self.systemHasTabBarAccessory
    /// The experiment's configuration: the app's, or one a test hands in.
    @ObservedObject var configuration = NativeHomeConfiguration.shared
    /// Whether the experiment is on: as the app has it, or as a test says.
    @ObservedObject var nativeHome = NativeHomeState.shared

    private var notice: NativeHomeStatusNotice? {
        guard nativeHome.isEnabled else {
            return nil
        }
        return .current(
            startup: viewModel.startup.notice,
            connectionStatus: viewModel.connectionStatus,
            disconnectedStyle: configuration.disconnectedStyle
        )
    }

    /// Whether the startup's details are shown from here: a sheet presents from the screen on top,
    /// so the tabs' copy stands down while a page covers them.
    private var isShowingDetails: Binding<Bool> {
        Binding(
            get: { level != .tabs(isCovered: true) && viewModel.isShowingStartupDetails },
            set: { viewModel.isShowingStartupDetails = $0 }
        )
    }

    func body(content: Content) -> some View {
        placed(content)
            .dashboardStartupProgress(host: viewModel, isPresented: isShowingDetails)
            // A link or a notification that takes the app somewhere clears what is over the pages.
            .dismissesOnAppNavigation {
                viewModel.isShowingStartupDetails = false
            }
    }

    @ViewBuilder private func placed(_ content: Content) -> some View {
        if #available(iOS 26.1, *), hasTabBarAccessory, level != .cover {
            content
                .tabViewBottomAccessory(isEnabled: notice != nil) {
                    accessory
                }
        } else {
            content
                .safeAreaInset(edge: .top, spacing: 0) {
                    if notice != nil {
                        accessory
                            .padding(.vertical, DesignSystem.Spaces.one)
                            .glassEffect()
                            .padding(.horizontal, DesignSystem.Spaces.two)
                            .transition(.move(edge: .top).combined(with: .opacity))
                    }
                }
                .animation(DesignSystem.Animation.default, value: notice)
        }
    }

    private static var systemHasTabBarAccessory: Bool {
        if #available(iOS 26.1, *) {
            true
        } else {
            false
        }
    }

    @ViewBuilder private var accessory: some View {
        if let startup = viewModel.startup.notice, notice != .disconnected {
            NativeHomeStartupAccessory(
                notice: startup,
                progress: StartupProgressView(
                    progress: viewModel.startup.progress,
                    coreState: viewModel.coreState
                ),
                strings: NativeHomeWords.current.panel.startup,
                onDetails: viewModel.startup.offersDetails ? { viewModel.isShowingStartupDetails = true } : nil
            )
        } else {
            NativeHomeDisconnectedAccessory(serverName: viewModel.server.info.name) {
                await viewModel.reconnect()
            }
        }
    }
}

@available(iOS 26.0, *)
#Preview {
    TabView {
        Color.clear
            .tabItem { Text(verbatim: "Home") }
    }
    .modifier(NativeHomeStatusAccessoryModifier(viewModel: NativeHomeViewModel(server: ServerFixture.standard)))
}
