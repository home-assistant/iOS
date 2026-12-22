import Foundation
@testable import HomeAssistant
import PromiseKit
import Shared

/// A tab bar over the same sidebar pages as `NativeTabBarViewModel.preview`, with the App Labs native
/// home switched on for it alone, and a coordinator that records what the bar asks of it.
@MainActor
enum NativeTabBarNativeHomeFixture {
    static func viewModel(
        suiteName: String,
        additionalServers: [Server] = [],
        isNativeHome: Bool = true,
        coordinator: MockAppCoordinator = MockAppCoordinator()
    ) -> NativeTabBarViewModel {
        let preview = NativeTabBarViewModel.preview(suiteName: suiteName)
        let server = preview.sidebar.server
        let userDefaults = UserDefaults(suiteName: suiteName) ?? .standard
        let viewModel = NativeTabBarViewModel(
            sidebar: preview.sidebar,
            overlayState: preview.overlayState,
            tabBarState: NativeTabBarState(),
            nativeHomeState: NativeHomeState(isEnabled: isNativeHome),
            extrasStore: NativeTabBarExtrasStore(userDefaults: userDefaults),
            servers: { [server] + additionalServers }
        )
        viewModel.appCoordinator = { .value(coordinator) }
        return viewModel
    }
}
