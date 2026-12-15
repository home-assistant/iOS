import CallbackURLKit
import FirebaseMessaging
@testable import HomeAssistant
import PromiseKit
@testable import Shared
import SharedTesting
import Testing
import UserNotifications

/// What opening a notification that asks to run a Shortcut reports back to Home Assistant, the debug
/// snooze action, what setting up notifications registers, and how a new Firebase token is stored and
/// registered.
///
/// `.sharedState`: the tests swap `Current.servers`, the cached APIs, the settings store and the
/// notification dispatcher, clear the CallbackURLKit manager's callback scheme, and set the host app's
/// notification categories (restored afterwards).
@Suite(.sharedState)
@MainActor
struct NotificationManagerShortcutTests {
    private struct World {
        let manager: NotificationManager
        let api: RecordingEventAPI
        let dispatcher: MockLocalNotificationDispatcher
        let settings: PrivateSettingsStore
    }

    private func withWorld(_ body: (World) async throws -> Void) async throws {
        let previousServers = Current.servers
        let previousCachedApis = Current.cachedApis
        let previousDispatcher = Current.notificationDispatcher
        let previousScheme = Manager.shared.callbackURLScheme
        let settings = PrivateSettingsStore()
        defer {
            Current.servers = previousServers
            Current.cachedApis = previousCachedApis
            Current.notificationDispatcher = previousDispatcher
            Manager.shared.callbackURLScheme = previousScheme
            settings.restore()
        }

        let servers = FakeServerManager()
        let server = IdleWebViewController.loopbackServer()
        servers.all.append(server)
        Current.servers = servers
        let api = RecordingEventAPI(server: server)
        Current.setCachedApi(api, for: server.identifier)
        let dispatcher = MockLocalNotificationDispatcher()
        Current.notificationDispatcher = dispatcher
        // Without a callback scheme the Shortcuts app is never opened: the run fails up front.
        Manager.shared.callbackURLScheme = nil

        try await body(World(manager: NotificationManager(), api: api, dispatcher: dispatcher, settings: settings))
    }

    private final class Completion {
        var done = false
    }

    private func respond(_ world: World, userInfo: [AnyHashable: Any], action: String) throws -> Bool {
        let content = UNMutableNotificationContent()
        content.title = "Title"
        content.body = "Body"
        content.userInfo = userInfo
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
        let response = try #require(
            responseFactory.perform(responseSelector, with: notification, with: action)?
                .takeUnretainedValue() as? UNNotificationResponse
        )

        let completion = Completion()
        world.manager.userNotificationCenter(.current(), didReceive: response) { completion.done = true }
        return completion.done
    }

    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(30)
        while !condition() {
            if Date() > deadline { return false }
            try? await Task.sleep(nanoseconds: 10_000_000)
        }
        return true
    }

    @Test(arguments: [false, true])
    func aShortcutThatCannotRunIsReportedAsAnError(ignoringResult: Bool) async throws {
        try await withWorld { world in
            var shortcut = ["name": "Arrive Home", "mood": "happy"]
            if ignoringResult {
                shortcut["ignore_result"] = "true"
            }
            let completed = try respond(
                world,
                userInfo: ["shortcut": shortcut],
                action: UNNotificationDefaultActionIdentifier
            )
            #expect(completed)

            await #expect(waitUntil { !world.api.events.isEmpty })
            let event = try #require(world.api.events.first)
            #expect(event.type == "ios.shortcut_run")
            #expect(event.data["name"] as? String == "Arrive Home")
            #expect(event.data["status"] as? String == "error")
            #expect(event.data["input"] as? [String: String] == shortcut)
            let device = try #require(event.data["device"] as? [String: String])
            #expect(device["sourceDevicePermanentID"] == AppConstants.PermanentID)
        }
    }

    @Test func aNotificationWithoutAShortcutSendsNoEvent() async throws {
        try await withWorld { world in
            let completed = try respond(
                world,
                userInfo: ["shortcut": ["mood": "nameless"]],
                action: UNNotificationDefaultActionIdentifier
            )
            #expect(completed)
            #expect(world.api.events.isEmpty)
        }
    }

    @Test func theDebugSnoozeRedeliversAfterTenSeconds() async throws {
        try await withWorld { world in
            let completed = try respond(
                world,
                userInfo: [:],
                action: NotificationSnoozeAction.debugTenSecondsActionIdentifier
            )
            #expect(completed)
            #expect(world.dispatcher.lastRescheduledDelay == 10)
            #expect(world.dispatcher.lastRescheduledContent?.title == "Title")
        }
    }

    @Test func setupMakesTheManagerTheNotificationCenterDelegate() async throws {
        try await withWorld { world in
            let center = UNUserNotificationCenter.current()
            let previousDelegate = center.delegate
            defer { center.delegate = previousDelegate }

            world.manager.setupNotifications()

            #expect(center.delegate === world.manager)
            #expect(Manager.shared.callbackURLScheme == Manager.urlSchemes?.first)
        }
    }

    @Test func setupRegistersTheAppsNotificationCategories() async throws {
        try await withWorld { world in
            let center = UNUserNotificationCenter.current()
            let previousDelegate = center.delegate
            let previousCategories = await center.notificationCategories()
            defer {
                center.delegate = previousDelegate
                center.setNotificationCategories(previousCategories)
            }
            center.setNotificationCategories([])

            world.manager.setupNotifications()

            var registered: Set<UNNotificationCategory> = []
            let deadline = Date().addingTimeInterval(30)
            while !registered.contains(where: { $0.identifier == "DYNAMIC" }), Date() < deadline {
                try await Task.sleep(nanoseconds: 20_000_000)
                registered = await center.notificationCategories()
            }
            #expect(registered.contains { $0.identifier == "DYNAMIC" })
        }
    }

    @Test func aNewFirebaseTokenIsStoredAndRegisteredWithEveryServer() async throws {
        try await withWorld { world in
            world.settings.prefs.set("old-token", forKey: "pushID")

            world.manager.messaging(Messaging.messaging(), didReceiveRegistrationToken: "new-token")
            #expect(Current.settingsStore.pushID == "new-token")
            await #expect(waitUntil { world.api.registrationUpdates == 1 })

            // The same token again is stored as is and registered once more.
            world.manager.messaging(Messaging.messaging(), didReceiveRegistrationToken: "new-token")
            #expect(Current.settingsStore.pushID == "new-token")
            await #expect(waitUntil { world.api.registrationUpdates == 2 })

            world.manager.messaging(Messaging.messaging(), didReceiveRegistrationToken: nil)
            #expect(Current.settingsStore.pushID == nil)
        }
    }
}
