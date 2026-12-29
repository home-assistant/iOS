import GRDB
@testable import HomeAssistant
import MediaPlayer
import PromiseKit
@testable import Shared
import SharedTesting
import Testing
import UIKit
import UserNotifications
import WebKit

/// The kiosk push commands that act on the web view on screen (camera overlay, volume, going
/// back to the kiosk dashboard). They reach the scene's web view controller and app coordinator, so
/// each test installs an idle controller that never loads anything and a recording coordinator.
///
/// `.sharedState`: the tests swap `Current.database`, `Current.kiosk` and `Current.servers`, and the
/// scene manager's controller and coordinator are process-wide.
@Suite(.sharedState)
@MainActor
struct NotificationManagerKioskWebViewTests {
    private final class Box {
        var done = false
    }

    private struct World {
        let manager: NotificationManager
        let controller: WebViewController
        let servers: FakeServerManager
        let database: DatabaseQueue
    }

    private func withWorld(
        kiosk: (FakeServerManager) -> KioskSettings = { _ in KioskSettings(showRemoteCommandConfirmations: false) },
        _ body: (World) async throws -> Void
    ) async throws {
        let previousDatabase = Current.database
        let previousKiosk = Current.kiosk
        let previousServers = Current.servers
        defer {
            Current.database = previousDatabase
            Current.kiosk = previousKiosk
            Current.servers = previousServers
        }

        let servers = FakeServerManager()
        let shown = IdleWebViewController.loopbackServer(webhookID: "shown-webhook")
        servers.all.append(shown)
        let database = try SettingsTestDatabase.make()
        let settings = kiosk(servers)
        try await database.write { db in
            try settings.insert(db, onConflict: .replace)
        }
        Current.database = { database }
        Current.kiosk = KioskModeManager()
        Current.servers = servers

        let controller = IdleWebViewController.make(server: shown)
        Current.sceneManager.setWebViewController(controller)

        try await body(World(
            manager: NotificationManager(),
            controller: controller,
            servers: servers,
            database: database
        ))
    }

    private func runKioskCommand(
        _ world: World,
        _ body: String,
        userInfo: [AnyHashable: Any] = [:]
    ) -> UNNotificationPresentationOptions? {
        let content = UNMutableNotificationContent()
        content.body = body
        content.userInfo = userInfo
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        return world.manager.kioskPushPresentationOptions(for: request)
    }

    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(30)
        while !condition() {
            if Date() > deadline { return false }
            try? await Task.sleep(nanoseconds: 10_000_000)
        }
        return true
    }

    /// Lets the main queue run everything already queued on it, twice over.
    private func drainMainQueue() async {
        for _ in 0 ..< 2 {
            await withCheckedContinuation { continuation in
                DispatchQueue.main.async { continuation.resume() }
            }
        }
    }

    private func response(_ content: UNNotificationContent, action: String) throws -> UNNotificationResponse {
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        let notificationFactory: AnyObject = UNNotification.self
        let notificationSelector = NSSelectorFromString("notificationWithRequest:date:")
        try #require(notificationFactory.responds(to: notificationSelector))
        let notification = try #require(
            notificationFactory.perform(notificationSelector, with: request, with: Date())?
                .takeUnretainedValue() as? UNNotification
        )
        let responseFactory: AnyObject = UNNotificationResponse.self
        let responseSelector = NSSelectorFromString("responseWithNotification:actionIdentifier:")
        try #require(responseFactory.responds(to: responseSelector))
        return try #require(
            responseFactory.perform(responseSelector, with: notification, with: action)?
                .takeUnretainedValue() as? UNNotificationResponse
        )
    }

    // MARK: - Camera

    /// Shows the camera, waits for the presentation attempt (the idle controller is in no window, so
    /// nothing comes up), then hides it again so the shared presenter is left clean.
    private func expectCamera(
        _ world: World,
        shownFor userInfo: [AnyHashable: Any],
        on server: Server
    ) async throws {
        let presenter = CameraOverlayPresenter.shared
        let camera = CameraOverlayPresenter.Camera(entityId: "camera.front_door", serverIdentifier: server.identifier)

        #expect(runKioskCommand(world, "kiosk_show_camera", userInfo: userInfo) == [])
        await #expect(waitUntil { presenter.displayedCamera == camera })
        await #expect(waitUntil { !presenter.isDisplaying(camera) })

        #expect(runKioskCommand(world, "kiosk_hide_camera") == [])
        await #expect(waitUntil { presenter.displayedCamera == nil })
    }

    @Test func showCameraUsesTheServerTheCommandCameFrom() async throws {
        try await withWorld { world in
            let sender = IdleWebViewController.loopbackServer(webhookID: "camera-webhook")
            world.servers.all.append(sender)

            try await expectCamera(
                world,
                shownFor: ["entity_id": "camera.front_door", "webhook_id": "camera-webhook"],
                on: sender
            )
            try await expectCamera(
                world,
                shownFor: ["homeassistant": ["entity_id": "camera.front_door", "webhook_id": "camera-webhook"]],
                on: sender
            )
            // A payload whose keys are not all strings is still read.
            let mixedKeys: [AnyHashable: Any] = [
                "entity_id": "camera.front_door",
                "webhook_id": "camera-webhook",
                1: "unrelated",
            ]
            try await expectCamera(world, shownFor: ["homeassistant": mixedKeys], on: sender)
        }
    }

    @Test func showCameraFallsBackToTheServerOnScreen() async throws {
        try await withWorld { world in
            try await expectCamera(
                world,
                shownFor: ["entity_id": "camera.front_door", "webhook_id": "unknown-webhook"],
                on: world.controller.server
            )
            try await expectCamera(world, shownFor: ["entity_id": "camera.front_door"], on: world.controller.server)
        }
    }

    @Test func tappingAShowCameraNotificationOpensTheCamera() async throws {
        try await withWorld { world in
            let content = UNMutableNotificationContent()
            content.body = "kiosk_show_camera"
            content.userInfo = ["entity_id": "camera.front_door"]
            let completed = Box()
            try world.manager.userNotificationCenter(
                .current(),
                didReceive: response(content, action: UNNotificationDefaultActionIdentifier),
                withCompletionHandler: { completed.done = true }
            )
            #expect(completed.done)

            let presenter = CameraOverlayPresenter.shared
            let camera = CameraOverlayPresenter.Camera(
                entityId: "camera.front_door",
                serverIdentifier: world.controller.server.identifier
            )
            await #expect(waitUntil { presenter.displayedCamera == camera })
            await #expect(waitUntil { !presenter.isDisplaying(camera) })
            presenter.hide(on: world.controller)
            #expect(presenter.displayedCamera == nil)
        }
    }

    // MARK: - Volume and dashboard

    @Test func setVolumeDrivesTheSystemVolumeViewInTheWebView() async throws {
        try await withWorld { world in
            // A payload whose keys are not all strings is still read.
            let mixedKeys: [AnyHashable: Any] = ["volume": 40, 1: "unrelated"]
            #expect(runKioskCommand(world, "kiosk_set_volume", userInfo: ["homeassistant": mixedKeys]) == [])

            let view = world.controller.view
            await #expect(waitUntil { view?.subviews.contains { $0 is MPVolumeView } == true })
            // The volume is applied a main-queue turn after the view is installed.
            await drainMainQueue()

            // Another volume command reuses the view already in place.
            #expect(runKioskCommand(world, "kiosk_set_volume", userInfo: ["volume": 0.4]) == [])
            await drainMainQueue()
            await drainMainQueue()
            #expect(view?.subviews.filter { $0 is MPVolumeView }.count == 1)
        }
    }

    @Test func screensaverModeIsReadFromAPayloadWithMixedKeys() async throws {
        try await withWorld { world in
            let mixedKeys: [AnyHashable: Any] = ["mode": "blank", 1: "unrelated"]
            #expect(runKioskCommand(world, "kiosk_set_screensaver_mode", userInfo: ["homeassistant": mixedKeys]) == [])
            let stored = try world.database.read { try KioskSettings.fetchOne($0) }
            #expect(stored?.screensaver.mode == .blank)
        }
    }

    @Test func defaultDashboardSwitchesToThePinnedServer() async throws {
        let pinned = IdleWebViewController.loopbackServer()
        try await withWorld(kiosk: { servers in
            servers.all.append(pinned)
            return KioskSettings(showRemoteCommandConfirmations: false, serverId: pinned.identifier.rawValue)
        }) { world in
            let coordinator = MockAppCoordinator()
            let previousCoordinator = Current.sceneManager.appCoordinator.value
            Current.sceneManager.registerAppCoordinator(coordinator)
            defer {
                if let previousCoordinator {
                    Current.sceneManager.registerAppCoordinator(previousCoordinator)
                }
            }

            #expect(runKioskCommand(world, "kiosk_default") == [])
            await #expect(waitUntil { coordinator.openedServers.map(\.identifier) == [pinned.identifier] })
        }
    }

    @Test func defaultDashboardStaysOnTheServerOnScreen() async throws {
        try await withWorld { world in
            let coordinator = MockAppCoordinator()
            let previousCoordinator = Current.sceneManager.appCoordinator.value
            Current.sceneManager.registerAppCoordinator(coordinator)
            defer {
                if let previousCoordinator {
                    Current.sceneManager.registerAppCoordinator(previousCoordinator)
                }
            }

            #expect(runKioskCommand(world, "kiosk_default") == [])
            await drainMainQueue()
            #expect(coordinator.openedServers.isEmpty)
        }
    }

    @Test func defaultDashboardAtLaunchWaitsForNativeHomeWithoutAWebView() async throws {
        try await withWorld { world in
            let sceneManager = SceneManager()
            let requested = Box()
            world.manager.kioskSceneManager = {
                requested.done = true
                return sceneManager
            }

            #expect(runKioskCommand(world, "kiosk_default") == [])
            await #expect(waitUntil { requested.done })

            let root = Box()
            let viewModel = NativeHomeViewModel(server: world.controller.server)
            defer { viewModel.stop() }
            let frontend = NativeHomeFrontend(viewModel: viewModel) { root.done = true }
            sceneManager.nativeFrontendDidStart(frontend)
            await #expect(waitUntil { root.done })
        }
    }

    @Test func catalystCommandsIgnoreGracefullyWhenNoDashboardWindowIsOpen() async throws {
        let previousCatalyst = Current.isCatalyst
        Current.isCatalyst = true
        defer { Current.isCatalyst = previousCatalyst }

        try await withWorld { world in
            let emptySceneManager = SceneManager()
            world.manager.kioskSceneManager = { emptySceneManager }

            #expect(runKioskCommand(world, "kiosk_show_camera", userInfo: ["entity_id": "camera.front_door"]) == [])
            #expect(runKioskCommand(world, "kiosk_hide_camera") == [])
            #expect(runKioskCommand(world, "kiosk_reload") == [])
            #expect(runKioskCommand(world, "kiosk_default") == [])
            await drainMainQueue()
            #expect(CameraOverlayPresenter.shared.displayedCamera == nil)
        }
    }

    @Test func catalystCommandsRouteToPreferredDashboardWindow() async throws {
        let previousCatalyst = Current.isCatalyst
        Current.isCatalyst = true
        defer { Current.isCatalyst = previousCatalyst }

        try await withWorld(kiosk: { _ in
            KioskSettings(enabled: true, acceptRemoteCommands: true, showRemoteCommandConfirmations: false)
        }) { world in
            // `IdleWebViewController.make` marks its controller retired; build a non-retired controller
            // with KVC-injected view (avoiding `viewDidLoad`) so `preferredWebViewController` selects it.
            let liveController = WebViewController(server: world.controller.server)
            liveController.webView = WKWebView()
            liveController.setValue(UIView(), forKey: "view")
            defer { liveController.retireFrontend() }

            let sceneManager = SceneManager()
            let coordinator = MockAppCoordinator()
            coordinator.frontend = liveController
            sceneManager.registerAppCoordinator(coordinator)
            sceneManager.setWebViewController(liveController)
            world.manager.kioskSceneManager = { sceneManager }

            let presenter = liveController.cameraOverlayPresenter
            let camera = CameraOverlayPresenter.Camera(
                entityId: "camera.front_door",
                serverIdentifier: liveController.server.identifier
            )
            #expect(runKioskCommand(world, "kiosk_show_camera", userInfo: ["entity_id": "camera.front_door"]) == [])
            await #expect(waitUntil { presenter.displayedCamera == camera })
            await #expect(waitUntil { !presenter.isDisplaying(camera) })

            #expect(runKioskCommand(world, "kiosk_hide_camera") == [])
            await #expect(waitUntil { presenter.displayedCamera == nil })

            #expect(runKioskCommand(world, "kiosk_reload") == [])
            #expect(runKioskCommand(world, "kiosk_default") == [])
            await drainMainQueue()
        }
    }
}
