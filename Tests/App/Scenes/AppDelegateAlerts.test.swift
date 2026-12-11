import Foundation
import GRDB
import HAKit
import HAKit_Mocks
@testable import HomeAssistant
import PromiseKit
@testable import Shared
import SharedTesting
import Testing
import UIKit

/// The alerts and menu links the test host's `AppDelegate` hands to the app coordinator: update
/// checks, server alerts and the notification category deprecation. The delegate is the host's own,
/// so its coordinator is swapped for a mock under `.sharedState` and put back afterwards.
@MainActor
@Suite(.sharedState, .isolatedEnvironment)
struct AppDelegateAlertsTests {
    private final class FakeUpdater: Updater {
        var result: Promise<AvailableUpdate> = .init(error: Updater.UpdateError.unsupportedPlatform)

        override var isSupported: Bool {
            true
        }

        override func check(dueToUserInteraction: Bool) -> Promise<AvailableUpdate> {
            result
        }
    }

    private final class FakeServerAlerter: ServerAlerter {
        var result: Promise<ServerAlert> = .init(error: ServerAlerter.AlerterError.privacyDisabled)
        var shown: [ServerAlert] = []

        override func check(dueToUserInteraction: Bool) -> Promise<ServerAlert> {
            result
        }

        override func markShown(alert: ServerAlert) {
            shown.append(alert)
        }
    }

    private struct Context {
        let delegate: AppDelegate
        let coordinator: MockAppCoordinator
    }

    private func withDelegate(_ body: (Context) async throws -> Void) async throws {
        let delegate = try #require(AppDelegate.shared)
        let coordinator = MockAppCoordinator()
        let previous = delegate.appCoordinator
        delegate.appCoordinator = { .value(coordinator) }
        defer { delegate.appCoordinator = previous }
        let database = try DatabaseQueue()
        for table in DatabaseQueue.tables() {
            try table.createIfNeeded(database: database)
        }
        Current.database = { database }
        Current.servers = FakeServerManager()
        Current.serverAlerter = FakeServerAlerter()
        try await body(Context(delegate: delegate, coordinator: coordinator))
    }

    private func waitUntil(_ condition: () -> Bool) async throws {
        let deadline = Date().addingTimeInterval(30)
        while !condition(), Date() < deadline {
            try await Task.sleep(for: .milliseconds(10))
        }
    }

    private func presentedAlert(_ coordinator: MockAppCoordinator) async throws -> UIAlertController {
        try await waitUntil { !coordinator.presentedViewControllers.isEmpty }
        return try #require(coordinator.presentedViewControllers.first as? UIAlertController)
    }

    @Test func theDefaultCoordinatorIsTheSceneManagers() throws {
        let delegate = try #require(AppDelegate.shared)
        #expect(delegate.appCoordinator() === delegate.sceneManager.appCoordinator)
    }

    // MARK: - Updates

    @Test func anAvailableUpdateOffersToOpenIt() async throws {
        try await withDelegate { context in
            let updater = FakeUpdater()
            updater.result = try .value(JSONDecoder().decode(AvailableUpdate.self, from: Data("""
            {"id": 1, "htmlUrl": "http://127.0.0.1:9/release", "tagName": "release/2026.12/1",
             "name": "2026.12", "prerelease": false, "assets": []}
            """.utf8)))
            Current.updater = updater

            context.delegate.checkForUpdate()

            let alert = try await presentedAlert(context.coordinator)
            #expect(alert.title == L10n.Updater.UpdateAvailable.title)
            #expect(alert.actions.map(\.title) == [L10n.Updater.UpdateAvailable.open("2026.12"), L10n.okLabel])
        }
    }

    @Test func aCheckTheUserAskedForReportsThatThereIsNoUpdate() async throws {
        try await withDelegate { context in
            Current.updater = FakeUpdater()

            context.delegate.checkForUpdate(UIButton())

            let alert = try await presentedAlert(context.coordinator)
            #expect(alert.title == L10n.Updater.NoUpdatesAvailable.title)
            #expect(alert.message == Updater.UpdateError.unsupportedPlatform.localizedDescription)
            #expect(alert.actions.map(\.title) == [L10n.okLabel])
        }
    }

    // MARK: - Server alerts

    @Test func aServerAlertIsShown() async throws {
        try await withDelegate { context in
            let alerter = FakeServerAlerter()
            let alert = ServerAlert(
                id: "alert",
                date: Date(timeIntervalSince1970: 1_700_000_000),
                url: URL(string: "http://127.0.0.1:9/alert")!,
                message: "Something happened",
                adminOnly: false,
                ios: .init(min: nil, max: nil),
                core: .init(min: nil, max: nil)
            )
            alerter.result = .value(alert)
            Current.serverAlerter = alerter

            context.delegate.checkForAlerts()

            try await waitUntil { !context.coordinator.shownAlerts.isEmpty }
            #expect(context.coordinator.shownAlerts == [alert])
            // Showing it counts towards its launches and posts its notification.
            #expect(alerter.shown == [alert])
            // Without notification categories there is no deprecation to warn about.
            #expect(context.coordinator.presentedViewControllers.isEmpty)
        }
    }

    /// A background launch has no window to show the banner in, so it counts nothing.
    @Test func anAlertIsNotCountedWithoutAWindowToShowItIn() async throws {
        try await withDelegate { context in
            let alerter = FakeServerAlerter()
            alerter.result = .value(ServerAlert(
                id: "alert",
                date: Date(timeIntervalSince1970: 1_700_000_000),
                url: URL(string: "http://127.0.0.1:9/alert")!,
                message: "Something happened",
                adminOnly: false,
                ios: .init(min: nil, max: nil),
                core: .init(min: nil, max: nil)
            ))
            Current.serverAlerter = alerter
            var askedForAWindow = false
            context.delegate.appCoordinator = {
                askedForAWindow = true
                return Guarantee<AppCoordinator>.pending().guarantee
            }

            context.delegate.checkForAlerts()

            try await waitUntil { askedForAWindow }
            #expect(askedForAWindow)
            #expect(alerter.shown.isEmpty)
            #expect(context.coordinator.shownAlerts.isEmpty)
        }
    }

    // MARK: - Notification category deprecation

    private func seenKey() -> String {
        "category-deprecation-3-" + Current.clientVersion().description
    }

    private func insertCategory() throws {
        try Current.database().write { db in
            try NotificationCategory(identifier: "doorbell", serverIdentifier: "server", name: "Doorbell").insert(db)
        }
    }

    /// Adds a server whose API answers the current user request with `isAdmin`.
    private func addServer(isAdmin: Bool) -> HAMockConnection {
        let servers = FakeServerManager()
        var info = ServerInfo.fake()
        info.connection.set(address: URL(string: "http://127.0.0.1:9"), for: .external)
        let server = servers.add(identifier: .init(rawValue: "category-server"), serverInfo: info)
        Current.servers = servers
        let connection = HAMockConnection()
        let api = HomeAssistantAPI(server: server)
        api.connection = connection
        Current.cachedApis = [server.identifier: api]
        return connection
    }

    private func answerCurrentUser(on connection: HAMockConnection, isAdmin: Bool) async throws {
        try await waitUntil { !connection.pendingRequests.isEmpty }
        let request = try #require(connection.pendingRequests.first)
        #expect(request.request.type.command == "auth/current_user")
        request.completion(.success(.dictionary([
            "id": "user",
            "name": "Jane",
            "is_owner": false,
            "is_admin": isAdmin,
        ])))
    }

    @Test func adminsAreToldAboutDeprecatedNotificationCategoriesOnce() async throws {
        try await withDelegate { context in
            let key = seenKey()
            UserDefaults.standard.removeObject(forKey: key)
            defer { UserDefaults.standard.removeObject(forKey: key) }
            try insertCategory()
            let connection = addServer(isAdmin: true)

            context.delegate.checkForAlerts()
            try await answerCurrentUser(on: connection, isAdmin: true)

            let alert = try await presentedAlert(context.coordinator)
            #expect(alert.title == L10n.Alerts.Deprecations.NotificationCategory.title)
            #expect(alert.message == L10n.Alerts.Deprecations.NotificationCategory.message("iOS-2022.4"))
            #expect(alert.actions.map(\.title) == [L10n.Nfc.List.learnMore, L10n.okLabel])

            // Once seen, it is not shown again: the user is not even looked up.
            let requests = connection.pendingRequests.count
            UserDefaults.standard.set(true, forKey: key)
            context.delegate.checkForAlerts()
            #expect(connection.pendingRequests.count == requests)
        }
    }

    @Test func nonAdminsAreNotToldAboutDeprecatedNotificationCategories() async throws {
        try await withDelegate { context in
            let key = seenKey()
            UserDefaults.standard.removeObject(forKey: key)
            try insertCategory()
            let connection = addServer(isAdmin: false)

            context.delegate.checkForAlerts()
            try await answerCurrentUser(on: connection, isAdmin: false)

            // The user check resolves on the main queue; queue behind it before checking.
            for _ in 0 ..< 5 {
                await withCheckedContinuation { continuation in
                    DispatchQueue.main.async { continuation.resume() }
                }
            }
            #expect(context.coordinator.presentedViewControllers.isEmpty)
        }
    }

    @Test func aFailedUserCheckShowsNothing() async throws {
        try await withDelegate { context in
            let key = seenKey()
            UserDefaults.standard.removeObject(forKey: key)
            try insertCategory()
            let connection = addServer(isAdmin: true)

            context.delegate.checkForAlerts()
            try await waitUntil { !connection.pendingRequests.isEmpty }
            let request = try #require(connection.pendingRequests.first)
            request.completion(.failure(.internal(debugDescription: "offline")))

            for _ in 0 ..< 5 {
                await withCheckedContinuation { continuation in
                    DispatchQueue.main.async { continuation.resume() }
                }
            }
            #expect(context.coordinator.presentedViewControllers.isEmpty)
        }
    }

    // MARK: - Translation keys

    @Test func translationKeysAreShownWhenTheDebugSettingIsOn() throws {
        let delegate = try #require(AppDelegate.shared)
        let previous = prefs.object(forKey: "showTranslationKeys")
        defer { prefs.set(previous, forKey: "showTranslationKeys") }

        delegate.setupLocalization()

        prefs.set(true, forKey: "showTranslationKeys")
        #expect(Current.localized.string("ok_label", "Localizable") == "ok_label")
        prefs.set(false, forKey: "showTranslationKeys")
        #expect(Current.localized.string("ok_label", "Localizable") != "ok_label")
    }

    // MARK: - Menu links

    @Test func menuLinksAreHandedToTheCoordinator() async throws {
        try await withDelegate { context in
            var opened: [String] = []
            context.coordinator.onOpenDeeplink = { opened.append($0) }
            let command = UICommand(
                title: "Energy",
                action: #selector(AppDelegate.openMenuUrl(_:)),
                propertyList: ["url": "homeassistant://navigate/energy"]
            )

            context.delegate.openMenuUrl(command)
            // Something that is not a menu command is ignored.
            context.delegate.openMenuUrl(NSObject())

            try await waitUntil { !opened.isEmpty || !context.coordinator.openedDeeplinksSelectingServer.isEmpty }
            #expect(
                (opened + context.coordinator.openedDeeplinksSelectingServer)
                    .map { $0.contains("energy") } == [true]
            )
        }
    }
}
