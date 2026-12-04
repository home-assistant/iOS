import Foundation
import GRDB
@testable import HomeAssistant
import PromiseKit
@testable import Shared
import SharedTesting
import Testing
import UIKit
import UserNotifications

/// The notification center delegate callbacks and the kiosk push commands of `NotificationManager`:
/// which presentation a foreground notification gets, what a tap, dismissal or snooze does, and how
/// each kiosk command reads its payload.
///
/// iOS has no public initializer for `UNNotification` or `UNNotificationResponse`, so these tests
/// build them through the long-standing class factories UserNotifications itself uses
/// (`notificationWithRequest:date:`, `responseWithNotification:actionIdentifier:`), checking first
/// that the class answers to them.
///
/// `.sharedState`: the tests swap `Current.database`, `Current.kiosk`, `Current.servers` and the
/// notification dispatcher, which the manager reads from promise callbacks on the main queue.
@Suite(.sharedState)
@MainActor
struct NotificationManagerDelegateTests {
    private final class FakeCommandHandler: NotificationCommandHandler {
        var payloads: [[String: Any]] = []
        var error: Error?

        func handle(_ payload: [String: Any]) -> Promise<Void> {
            payloads.append(payload)
            if let error {
                return .init(error: error)
            }
            return .value(())
        }
    }

    private final class CancelledPushActionAPI: HomeAssistantAPI {
        override func handlePushAction(for info: PushActionInfo) -> Promise<Void> {
            Promise(error: NSError(domain: NSURLErrorDomain, code: NSURLErrorCancelled))
        }
    }

    private struct World {
        let manager: NotificationManager
        let dispatcher: MockLocalNotificationDispatcher
        let handler: FakeCommandHandler
        let database: DatabaseQueue
    }

    private enum TestError: Error {
        case failed
    }

    private func withWorld(
        kiosk: KioskSettings = KioskSettings(showRemoteCommandConfirmations: false),
        servers: FakeServerManager = FakeServerManager(),
        _ body: (World) async throws -> Void
    ) async throws {
        let previousDatabase = Current.database
        let previousKiosk = Current.kiosk
        let previousSensors = Current.sensors
        let previousServers = Current.servers
        let previousDispatcher = Current.notificationDispatcher
        defer {
            Current.database = previousDatabase
            Current.kiosk = previousKiosk
            Current.sensors = previousSensors
            Current.servers = previousServers
            Current.notificationDispatcher = previousDispatcher
        }

        Current.sensors = SensorContainer()
        let database = try SettingsTestDatabase.make()
        try await database.write { db in
            try kiosk.insert(db, onConflict: .replace)
        }
        Current.database = { database }
        Current.kiosk = KioskModeManager()
        Current.servers = servers
        let dispatcher = MockLocalNotificationDispatcher()
        Current.notificationDispatcher = dispatcher

        let manager = NotificationManager()
        let handler = FakeCommandHandler()
        manager.commandManager.register(command: "test_command", handler: handler)
        try await body(World(manager: manager, dispatcher: dispatcher, handler: handler, database: database))
    }

    // MARK: - Building notifications

    private func content(
        body: String = "Something happened",
        userInfo: [AnyHashable: Any] = [:],
        sound: Bool = false
    ) -> UNMutableNotificationContent {
        let content = UNMutableNotificationContent()
        content.title = "Title"
        content.body = body
        content.userInfo = userInfo
        if sound {
            content.sound = .default
        }
        return content
    }

    private func notification(_ content: UNNotificationContent) throws -> UNNotification {
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        let factory: AnyObject = UNNotification.self
        let selector = NSSelectorFromString("notificationWithRequest:date:")
        try #require(factory.responds(to: selector))
        let made = factory.perform(selector, with: request, with: Date())?.takeUnretainedValue()
        return try #require(made as? UNNotification)
    }

    private func response(_ content: UNNotificationContent, action: String) throws -> UNNotificationResponse {
        let notification = try notification(content)
        let factory: AnyObject = UNNotificationResponse.self
        let selector = NSSelectorFromString("responseWithNotification:actionIdentifier:")
        try #require(factory.responds(to: selector))
        let made = factory.perform(selector, with: notification, with: action)?.takeUnretainedValue()
        return try #require(made as? UNNotificationResponse)
    }

    private final class Box<Value>: @unchecked Sendable {
        private let lock = NSLock()
        private var stored: Value?
        var value: Value? { lock.withLock { stored } }
        func set(_ value: Value) { lock.withLock { stored = value } }
    }

    /// Polls (at most ten seconds) for a completion handler that may run on a later main-queue turn.
    private func wait<Value>(for box: Box<Value>) async -> Value? {
        let deadline = Date().addingTimeInterval(10)
        while box.value == nil, Date() < deadline {
            try? await Task.sleep(nanoseconds: 10_000_000)
        }
        return box.value
    }

    private func presentation(
        _ world: World,
        for content: UNNotificationContent
    ) async throws -> UNNotificationPresentationOptions? {
        let box = Box<UNNotificationPresentationOptions>()
        try world.manager.userNotificationCenter(
            .current(),
            willPresent: notification(content),
            withCompletionHandler: { box.set($0) }
        )
        return await wait(for: box)
    }

    private func respond(_ world: World, to content: UNNotificationContent, action: String) async throws -> Bool {
        let box = Box<Bool>()
        try world.manager.userNotificationCenter(
            .current(),
            didReceive: response(content, action: action),
            withCompletionHandler: { box.set(true) }
        )
        return await wait(for: box) == true
    }

    // MARK: - Foreground presentation

    @Test func commandsRunWithoutABanner() async throws {
        try await withWorld { world in
            let silent = try await presentation(
                world,
                for: content(userInfo: ["homeassistant": ["command": "test_command"]])
            )
            #expect(silent == [])
            let withSound = try await presentation(
                world,
                for: content(userInfo: ["homeassistant": ["command": "test_command"]], sound: true)
            )
            #expect(withSound == [.sound])
            #expect(world.handler.payloads.count == 2)

            world.handler.error = TestError.failed
            let failed = try await presentation(
                world,
                for: content(userInfo: ["homeassistant": ["command": "test_command"]])
            )
            #expect(failed == [])
        }
    }

    @Test func unknownCommandsFallBackToABanner() async throws {
        try await withWorld { world in
            let options = try await presentation(
                world,
                for: content(userInfo: ["homeassistant": ["command": "not_a_command"]])
            )
            #expect(options == [.badge, .sound, .list, .banner])
        }
    }

    @Test func loggerNotificationsAreNotShownInTheForeground() async throws {
        try await withWorld { world in
            let options = try await presentation(
                world,
                for: content(userInfo: ["is_xcglogger_notify_category": true])
            )
            if UIApplication.shared.applicationState != .background {
                #expect(options == [])
            }
        }
    }

    @Test func kioskCommandsAreNotShown() async throws {
        try await withWorld { world in
            let options = try await presentation(
                world,
                for: content(body: "kiosk_set_screensaver_mode", userInfo: ["mode": "dim"])
            )
            #expect(options == [])
            let stored = try storedKiosk(world)
            #expect(stored?.screensaver.mode == .dim)
        }
    }

    @Test func presentationOptionsComeFromThePayload() async throws {
        try await withWorld { world in
            let all = try await presentation(
                world,
                for: content(userInfo: ["presentation_options": ["sound", "badge", "list", "banner"]])
            )
            #expect(all == [.sound, .badge, .list, .banner])

            let bannerOnly = try await presentation(world, for: content(userInfo: ["presentation_options": ["banner"]]))
            #expect(bannerOnly == [.banner])

            let soundFromContent = try await presentation(
                world,
                for: content(userInfo: ["presentation_options": [String]()], sound: true)
            )
            #expect(soundFromContent == [.sound])

            let defaults = try await presentation(world, for: content())
            #expect(defaults == [.badge, .sound, .list, .banner])
        }
    }

    // MARK: - Responses

    @Test func dismissingIsIgnored() async throws {
        try await withWorld { world in
            let completed = try await respond(
                world,
                to: content(userInfo: ["homeassistant": ["command": "test_command"]]),
                action: UNNotificationDismissActionIdentifier
            )
            #expect(completed)
            #expect(world.handler.payloads.isEmpty)
        }
    }

    @Test func snoozingReschedulesLocally() async throws {
        try await withWorld { world in
            let completed = try await respond(world, to: content(), action: "HA_SNOOZE_15")
            #expect(completed)
            let delay = try #require(world.dispatcher.lastRescheduledDelay)
            #expect(Int(delay) == 900)
            #expect(world.dispatcher.lastRescheduledContent?.body == "Something happened")
        }
    }

    @Test func aTapRunsTheCommandEvenWithoutAServer() async throws {
        try await withWorld { world in
            let completed = try await respond(
                world,
                to: content(userInfo: ["homeassistant": ["command": "test_command"]]),
                action: UNNotificationDefaultActionIdentifier
            )
            #expect(completed)
            #expect(world.handler.payloads.count == 1)
        }
    }

    @Test func aTapWithNothingToOpenCompletes() async throws {
        let servers = FakeServerManager()
        _ = servers.addFake()
        try await withWorld(servers: servers) { world in
            let completed = try await respond(world, to: content(), action: UNNotificationDefaultActionIdentifier)
            #expect(completed)
            #expect(world.dispatcher.lastNotificationSent == nil)
        }
    }

    /// An action button is forwarded to the server; without a reachable URL there is no API, and the
    /// handler still completes.
    @Test func anActionWithoutAnAPICompletes() async throws {
        let servers = FakeServerManager()
        var info = ServerInfo.fake()
        info.connection.set(address: nil, for: .external)
        _ = servers.add(identifier: .init(rawValue: "offline"), serverInfo: info)
        try await withWorld(servers: servers) { world in
            let completed = try await respond(
                world,
                to: content(userInfo: ["homeassistant": ["action_data": "value"]]),
                action: "CUSTOM_ACTION"
            )
            #expect(completed)
            let sent = try #require(world.dispatcher.lastNotificationSent)
            #expect(sent.id == .notificationActionFailed)
            #expect(sent.body == L10n.NotificationActionFailed.body)
        }
    }

    @Test func aFailedActionNamesTheActionInTheFailureNotification() async throws {
        let servers = FakeServerManager()
        var info = ServerInfo.fake()
        info.connection.set(address: nil, for: .external)
        _ = servers.add(identifier: .init(rawValue: "offline"), serverInfo: info)
        try await withWorld(servers: servers) { world in
            let completed = try await respond(
                world,
                to: content(userInfo: ["actions": [["action": "TURN_ON_TEA", "title": "Turn Back On"]]]),
                action: "TURN_ON_TEA"
            )
            #expect(completed)
            let sent = try #require(world.dispatcher.lastNotificationSent)
            #expect(sent.id == .notificationActionFailed)
            #expect(sent.title == L10n.NotificationActionFailed.title)
            #expect(sent.body == L10n.NotificationActionFailed.bodyWithAction("Turn Back On"))
        }
    }

    @Test func aCancelledActionRequestTellsTheUser() async throws {
        let servers = FakeServerManager()
        let server = servers.addFake()
        let previousCachedApis = Current.cachedApis
        defer { Current.cachedApis = previousCachedApis }
        Current.setCachedApi(CancelledPushActionAPI(server: server), for: server.identifier)

        try await withWorld(servers: servers) { world in
            let completed = try await respond(
                world,
                to: content(userInfo: ["actions": [["action": "TURN_ON_TEA", "title": "Turn Back On"]]]),
                action: "TURN_ON_TEA"
            )
            #expect(completed)
            let sent = try #require(world.dispatcher.lastNotificationSent)
            #expect(sent.id == .notificationActionFailed)
            #expect(sent.body == L10n.NotificationActionFailed.bodyWithAction("Turn Back On"))
        }
    }

    // MARK: - Kiosk commands

    private func runKioskCommand(_ world: World, _ body: String, userInfo: [AnyHashable: Any] = [:]) -> Bool {
        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content(body: body, userInfo: userInfo),
            trigger: nil
        )
        return world.manager.kioskPushPresentationOptions(for: request) == []
    }

    /// What the kiosk commands wrote; `Current.kiosk.settings` only catches up through an observation.
    private func storedKiosk(_ world: World) throws -> KioskSettings? {
        try world.database.read { try KioskSettings.fetchOne($0) }
    }

    @Test func screensaverCommandsUpdateTheKioskSettings() async throws {
        try await withWorld { world in
            #expect(runKioskCommand(
                world,
                "kiosk_set_screensaver_mode",
                userInfo: ["homeassistant": ["mode": "Blank "]]
            ))
            let blank = try storedKiosk(world)
            #expect(blank?.screensaver.mode == .blank)
            #expect(runKioskCommand(world, "kiosk_set_screensaver_mode", userInfo: ["mode": "disco"]))
            let unchanged = try storedKiosk(world)
            #expect(unchanged?.screensaver.mode == .blank)

            #expect(runKioskCommand(world, "kiosk_set_screensaver_brightness", userInfo: ["level": 40]))
            let dimmed = try storedKiosk(world)
            let dimLevel = try #require(dimmed?.screensaver.dimLevel)
            #expect(abs(dimLevel - 0.4) < 0.001)
            #expect(runKioskCommand(world, "kiosk_set_screensaver_brightness"))
            let stillDimmed = try storedKiosk(world)
            #expect(stillDimmed?.screensaver.dimLevel == dimLevel)
        }
    }

    @Test func commandsWithoutTheirPayloadAreIgnored() async throws {
        try await withWorld { world in
            let previousBrightness = Current.setScreenBrightness
            defer { Current.setScreenBrightness = previousBrightness }
            var brightness: CGFloat?
            Current.setScreenBrightness = { brightness = $0 }

            #expect(runKioskCommand(world, "kiosk_set_brightness"))
            #expect(runKioskCommand(world, "kiosk_set_volume"))
            // Camera commands need a camera entity.
            #expect(runKioskCommand(world, "kiosk_show_camera"))
            #expect(runKioskCommand(world, "kiosk_show_camera", userInfo: ["entity_id": "light.kitchen"]))
            #expect(runKioskCommand(world, "kiosk_show_camera", userInfo: ["homeassistant": ["entity_id": "switch.x"]]))
            #expect(runKioskCommand(world, "kiosk_hide_camera"))
            #expect(runKioskCommand(world, "kiosk_hide_screensaver"))
            #expect(brightness == nil)
        }
    }

    @Test func macOnlyConsumesTheThreeDashboardCommands() async throws {
        let wasCatalyst = Current.isCatalyst
        Current.isCatalyst = true
        let previous = Current.settingsStore.macDashboardCommandsEnabled
        defer {
            Current.isCatalyst = wasCatalyst
            Current.settingsStore.macDashboardCommandsEnabled = previous
        }
        Current.settingsStore.macDashboardCommandsEnabled = true

        try await withWorld { world in
            for command in KioskPushCommand.allCases {
                let expected = [KioskPushCommand.showCamera, .hideCamera, .defaultDashboard].contains(command)
                #expect(runKioskCommand(world, command.rawValue) == expected)
            }
            #expect(!runKioskCommand(world, "kiosk_unknown"))
            Current.settingsStore.macDashboardCommandsEnabled = false
            for command in [KioskPushCommand.showCamera, .hideCamera, .defaultDashboard] {
                let options = try await presentation(world, for: content(body: command.rawValue))
                #expect(options?.contains(.banner) == true)
            }
            let tapped = try await respond(
                world,
                to: content(body: "kiosk_show_camera", userInfo: [
                    "entity_id": "camera.doorbell",
                    "homeassistant": ["command": "test_command"],
                ]),
                action: UNNotificationDefaultActionIdentifier
            )
            #expect(tapped)
            #expect(world.handler.payloads.isEmpty)
        }
    }

    @Test func macDashboardCommandsWorkOnTheActiveServerWithoutKioskMode() async throws {
        let servers = FakeServerManager()
        let server = servers.addFake()
        let frontend = MockWebViewController()
        frontend.server = server
        let previous = Current.settingsStore.macDashboardCommandsEnabled
        defer { Current.settingsStore.macDashboardCommandsEnabled = previous }
        Current.settingsStore.macDashboardCommandsEnabled = true

        try await withWorld(
            kiosk: KioskSettings(enabled: false, acceptRemoteCommands: false),
            servers: servers
        ) { world in
            let presenter = frontend.cameraOverlayPresenter
            let webhookId = server.info.connection.webhookID
            let show = content(userInfo: ["homeassistant": ["webhook_id": webhookId, "entity_id": "camera.doorbell"]])
            let command = content(userInfo: ["webhook_id": webhookId])
            world.manager.handleMacDashboardCommand(.showCamera, content: show, on: frontend)
            #expect(presenter.displayedCamera?.entityId == "camera.doorbell")
            let overlay = try #require(frontend.overlayedController)
            presenter.overlayDidAppear(overlay)

            world.manager.handleMacDashboardCommand(.hideCamera, content: command, on: frontend)
            #expect(frontend.dismissOverlayControllerCalled)
            #expect(!frontend.navigateToRootCalled)
            presenter.overlayDidDisappear(overlay)
            frontend.dismissOverlayControllerLastCompletion?()
            frontend.overlayedController = nil

            world.manager.handleMacDashboardCommand(.showCamera, content: show, on: frontend)
            try presenter.overlayDidAppear(#require(frontend.overlayedController))
            frontend.dismissOverlayControllerCalled = false
            world.manager.handleMacDashboardCommand(
                .defaultDashboard,
                content: command,
                on: frontend
            )
            #expect(frontend.navigateToRootCalled)
            #expect(frontend.dismissOverlayControllerCalled)
        }
    }

    @Test func macDashboardCommandsIgnoreDisabledAndMismatchedDestinations() async throws {
        let servers = FakeServerManager()
        let server = servers.addFake()
        let frontend = MockWebViewController()
        let previous = Current.settingsStore.macDashboardCommandsEnabled
        defer { Current.settingsStore.macDashboardCommandsEnabled = previous }

        try await withWorld(servers: servers) { world in
            let request = content(userInfo: ["webhook_id": server.info.connection.webhookID])
            Current.settingsStore.macDashboardCommandsEnabled = true
            world.manager.handleMacDashboardCommand(
                .defaultDashboard,
                content: request,
                on: frontend
            )
            #expect(!frontend.navigateToRootCalled)

            frontend.server = server
            let invalid = content(userInfo: ["webhook_id": server.info.connection.webhookID, "entity_id": "light.hall"])
            world.manager.handleMacDashboardCommand(.showCamera, content: invalid, on: frontend)
            #expect(!frontend.presentOverlayControllerCalled)

            frontend.unrelatedDashboardModal = UIViewController()
            let valid = content(userInfo: [
                "webhook_id": server.info.connection.webhookID,
                "entity_id": "camera.doorbell",
            ])
            world.manager.handleMacDashboardCommand(.showCamera, content: valid, on: frontend)
            world.manager.handleMacDashboardCommand(.defaultDashboard, content: request, on: frontend)
            #expect(!frontend.presentOverlayControllerCalled)
            #expect(!frontend.navigateToRootCalled)
            #expect(frontend.dashboardModal === frontend.unrelatedDashboardModal)
            frontend.unrelatedDashboardModal = nil

            Current.settingsStore.macDashboardCommandsEnabled = false
            world.manager.handleMacDashboardCommand(
                .defaultDashboard,
                content: request,
                on: frontend
            )
            #expect(!frontend.navigateToRootCalled)
        }
    }

    @Test(arguments: [KioskPushCommand.hideCamera, .defaultDashboard])
    func macDashboardDismissalCancelsAnInFlightCameraReplacement(_ command: KioskPushCommand) async throws {
        let servers = FakeServerManager()
        let server = servers.addFake()
        let frontend = MockWebViewController()
        frontend.server = server
        let previous = Current.settingsStore.macDashboardCommandsEnabled
        defer { Current.settingsStore.macDashboardCommandsEnabled = previous }
        Current.settingsStore.macDashboardCommandsEnabled = true

        try await withWorld(servers: servers) { world in
            let webhookId = server.info.connection.webhookID
            @MainActor
            func send(_ command: KioskPushCommand, entityId: String? = nil) {
                var userInfo = ["webhook_id": webhookId]
                userInfo["entity_id"] = entityId
                world.manager.handleMacDashboardCommand(command, content: content(userInfo: userInfo), on: frontend)
            }

            send(.showCamera, entityId: "camera.doorbell")
            let outgoing = try #require(frontend.overlayedController)
            frontend.cameraOverlayPresenter.overlayDidAppear(outgoing)
            frontend.defersDashboardCameraReplacement = true
            send(.showCamera, entityId: "camera.backyard")
            let finishReplacing = try #require(frontend.finishDashboardCameraReplacement)
            #expect(frontend.dashboardModal === outgoing)
            #expect(frontend.cameraOverlayPresenter.owns(outgoing))

            frontend.presentOverlayControllerCalled = false
            send(command)
            #expect(frontend.navigateToRootCalled == (command == .defaultDashboard))
            frontend.cameraOverlayPresenter.overlayDidDisappear(outgoing)
            finishReplacing()
            #expect(!frontend.presentOverlayControllerCalled)
            #expect(frontend.dashboardModal == nil)
            #expect(frontend.cameraOverlayPresenter.displayedCamera == nil)
            #expect(!frontend.cameraOverlayPresenter.owns(outgoing))
        }
    }

    @Test func missingWebhookOnlyFallsBackWithOneServer() async throws {
        let servers = FakeServerManager()
        let server = servers.addFake()
        let frontend = MockWebViewController()
        frontend.server = server
        let previous = Current.settingsStore.macDashboardCommandsEnabled
        defer { Current.settingsStore.macDashboardCommandsEnabled = previous }
        Current.settingsStore.macDashboardCommandsEnabled = true

        try await withWorld(servers: servers) { world in
            let noWebhook = content()
            let unknownWebhook = content(userInfo: ["webhook_id": "unknown"])
            world.manager.handleMacDashboardCommand(.defaultDashboard, content: unknownWebhook, on: frontend)
            #expect(!frontend.navigateToRootCalled)
            world.manager.handleMacDashboardCommand(.defaultDashboard, content: noWebhook, on: frontend)
            #expect(frontend.navigateToRootCalled)
            frontend.navigateToRootCalled = false
            servers.addFake()
            world.manager.handleMacDashboardCommand(.defaultDashboard, content: noWebhook, on: frontend)
            #expect(!frontend.navigateToRootCalled)
        }
    }

    // MARK: - Remote notification registration

    @Test func registrationCallbacksDoNotRequireFirebase() async throws {
        try await withWorld { world in
            world.manager.didFailToRegisterForRemoteNotifications(error: TestError.failed)
            world.manager.didRegisterForRemoteNotifications(deviceToken: Data([0x01, 0xAB, 0xFF]))

            let handled = Box<UIBackgroundFetchResult>()
            world.manager.didReceiveRemoteNotification(
                userInfo: ["homeassistant": ["command": "test_command"]],
                fetchCompletionHandler: { handled.set($0) }
            )
            await #expect(wait(for: handled) == .newData)
            #expect(world.handler.payloads.count == 1)

            let notACommand = Box<UIBackgroundFetchResult>()
            world.manager.didReceiveRemoteNotification(
                userInfo: ["aps": ["alert": "Hi"]],
                fetchCompletionHandler: { notACommand.set($0) }
            )
            await #expect(wait(for: notACommand) == .failed)
        }
    }
}
