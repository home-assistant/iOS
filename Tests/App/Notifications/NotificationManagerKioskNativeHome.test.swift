import GRDB
@testable import HomeAssistant
import MediaPlayer
@testable import Shared
import SharedTesting
import Testing
import UIKit
import UserNotifications

/// The kiosk push commands that act on the frontend, with the App Labs native home's pages as the
/// frontend on screen: they reload the pages, go back to where they open, and put the volume view
/// in their window.
///
/// `.sharedState`: swaps `Current.database`, `Current.kiosk` and `Current.servers`, and registers a
/// coordinator with the process-wide scene manager.
@Suite(.sharedState)
@MainActor
struct NotificationManagerKioskNativeHomeTests {
    @Test func reloadingReadsTheAppsOwnPagesAgain() async throws {
        try await withNativeFrontend { manager, stub, frontend, _ in
            #expect(run(manager, "kiosk_reload") == [])
            let read = await waitUntil { frontend.viewModel.dashboard != nil }
            #expect(read)
            #expect(stub.connection.sentCommands.contains("config/area_registry/list"))
        }
    }

    @Test func theDefaultDashboardIsThePageTheyOpenOn() async throws {
        try await withNativeFrontend { manager, _, _, roots in
            #expect(run(manager, "kiosk_default") == [])
            let went = await waitUntil { roots() == 1 }
            #expect(went)
        }
    }

    @Test func theVolumeViewGoesInTheirWindow() async throws {
        try await withNativeFrontend { manager, _, frontend, _ in
            let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
            window.rootViewController = UIViewController()
            window.isHidden = false
            defer {
                window.isHidden = true
                window.rootViewController = nil
            }
            frontend.window = window

            #expect(run(manager, "kiosk_set_volume", userInfo: ["volume": 0.3]) == [])
            let installed = await waitUntil { window.subviews.contains { $0 is MPVolumeView } }
            #expect(installed)
            for view in window.subviews where view is MPVolumeView {
                view.removeFromSuperview()
            }
        }
    }

    // MARK: - Helpers

    private func run(
        _ manager: NotificationManager,
        _ body: String,
        userInfo: [AnyHashable: Any] = [:]
    ) -> UNNotificationPresentationOptions? {
        let content = UNMutableNotificationContent()
        content.body = body
        content.userInfo = userInfo
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        return manager.kioskPushPresentationOptions(for: request)
    }

    private func withNativeFrontend(
        _ body: (NotificationManager, NativeHomeServerStub, NativeHomeFrontend, () -> Int) async throws -> Void
    ) async throws {
        let previousDatabase = Current.database
        let previousKiosk = Current.kiosk
        let previousIcons = Current.entityComponentIcons
        let previousCoordinator = Current.sceneManager.appCoordinator.value
        defer {
            Current.database = previousDatabase
            Current.kiosk = previousKiosk
            Current.entityComponentIcons = previousIcons
            if let previousCoordinator {
                Current.sceneManager.registerAppCoordinator(previousCoordinator)
            }
        }
        let database = try SettingsTestDatabase.make()
        try await database.write { db in
            try KioskSettings(showRemoteCommandConfirmations: false).insert(db, onConflict: .replace)
        }
        Current.database = { database }
        Current.kiosk = KioskModeManager()
        Current.entityComponentIcons = { NativeHomeIconsStub() }

        let stub = NativeHomeServerStub()
        let viewModel = NativeHomeViewModel(server: stub.server)
        defer {
            viewModel.stop()
            NativeHomeCache.remove(serverId: stub.server.identifier.rawValue)
        }
        var roots = 0
        let frontend = NativeHomeFrontend(viewModel: viewModel) { roots += 1 }
        let coordinator = MockAppCoordinator()
        coordinator.frontend = frontend
        Current.sceneManager.registerAppCoordinator(coordinator)
        // The scene manager keeps the last coordinator registered when there was none before: it
        // must not hand the next test these pages as the frontend on screen.
        defer { coordinator.frontend = nil }

        try await body(NotificationManager(), stub, frontend, { roots })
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
