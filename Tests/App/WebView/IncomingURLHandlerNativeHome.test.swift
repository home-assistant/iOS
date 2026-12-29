@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing
import UIKit

/// Links that open something over the frontend, with the App Labs native home's pages as the
/// frontend on screen: Assist opens over them, and a camera in the app's player in their window.
///
/// `.sharedState`: installs a server in `Current` and registers a coordinator with the process-wide
/// scene manager.
@Suite(.sharedState)
@MainActor
struct IncomingURLHandlerNativeHomeTests {
    @Test func anAssistLinkOpensAssistOverTheAppsOwnPages() async throws {
        try await withNativeFrontend { stub, frontend, coordinator in
            let handler = IncomingURLHandler(coordinator: coordinator)
            let url = try #require(URL(
                string: "homeassistant://assist?serverId=\(stub.server.identifier.rawValue)&pipelineId=p1&startListening=true"
            ))

            #expect(handler.handle(url: url))

            let shown = await waitUntil { frontend.viewModel.router.assist != nil }
            try #require(shown)
            let assist = try #require(frontend.viewModel.router.assist)
            #expect(assist.pipelineId == "p1")
            #expect(assist.startsListening)
            #expect(assist.serverIdentifier == stub.server.identifier)
            #expect(coordinator.dismissPresentedContentCallCount == 1)
        }
    }

    @Test func aCameraIsShownInTheAppsPlayerOverTheirWindow() async throws {
        try await withNativeFrontend { stub, frontend, coordinator in
            let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
            let root = UIViewController()
            window.rootViewController = root
            window.isHidden = false
            defer {
                root.dismiss(animated: false)
                window.isHidden = true
                window.rootViewController = nil
            }
            frontend.window = window

            let handler = IncomingURLHandler(coordinator: coordinator)
            handler.presentCamera("camera.door", stub.server.identifier.rawValue)

            let presented = await waitUntil { root.presentedViewController != nil }
            #expect(presented)
        }
    }

    @Test func aMyLinkIsFollowedInTheAppsOwnPages() async throws {
        try await withNativeFrontend { _, frontend, coordinator in
            await frontend.viewModel.start()
            let handler = IncomingURLHandler(coordinator: coordinator)
            handler.isNativeHomeEnabled = { true }

            // A link the website knows and this version of the app does not: the pages say so.
            let url = try #require(URL(string: "https://my.home-assistant.io/redirect/nope/"))
            #expect(handler.handle(url: url))

            let followed = await waitUntil { frontend.viewModel.router.unsupportedAction != nil }
            #expect(followed)
            #expect(frontend.viewModel.router.unsupportedAction?.title == L10n.NativeHome.MyLink.title)
            #expect(coordinator.presentedViewControllers.isEmpty)
        }
    }

    // MARK: - Helpers

    private func withNativeFrontend(
        _ body: (NativeHomeServerStub, NativeHomeFrontend, MockAppCoordinator) async throws -> Void
    ) async throws {
        let previousIcons = Current.entityComponentIcons
        let previousCoordinator = Current.sceneManager.appCoordinator.value
        defer {
            Current.entityComponentIcons = previousIcons
            if let previousCoordinator {
                Current.sceneManager.registerAppCoordinator(previousCoordinator)
            }
        }
        Current.entityComponentIcons = { NativeHomeIconsStub() }
        let stub = NativeHomeServerStub()
        let viewModel = NativeHomeViewModel(server: stub.server)
        defer {
            viewModel.stop()
            NativeHomeCache.remove(serverId: stub.server.identifier.rawValue)
        }
        let frontend = NativeHomeFrontend(viewModel: viewModel) {}
        let coordinator = MockAppCoordinator()
        coordinator.frontend = frontend
        Current.sceneManager.registerAppCoordinator(coordinator)
        // The scene manager keeps the last coordinator registered when there was none before: it
        // must not hand the next test these pages as the frontend on screen.
        defer { coordinator.frontend = nil }
        try await body(stub, frontend, coordinator)
    }

    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(30)
        while !condition() {
            if Date() > deadline {
                return false
            }
            try? await Task.sleep(for: .milliseconds(20))
        }
        return true
    }
}
