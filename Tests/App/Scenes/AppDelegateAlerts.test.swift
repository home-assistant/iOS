import Foundation
import GRDB
import HAKit
@testable import HomeAssistant
import PromiseKit
@testable import Shared
import SharedTesting
import Testing
import UIKit

/// The alerts and menu links the test host's `AppDelegate` hands to the app coordinator: update
/// checks and server alerts. The delegate is the host's own, so its coordinator is swapped for a mock
/// under `.sharedState` and put back afterwards.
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

            let open = try #require(context.coordinator.presentedAlerts.first?.actions.first?.handler)
            await RecordingURLOpener.with { opener in
                open()
                #expect(opener.openedURLs.map(\.url.absoluteString) == ["http://127.0.0.1:9/release"])
            }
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

    // MARK: - Models

    @Test func theModelsFollowWhetherTheAppIsInFront() async throws {
        let previous = LegacyModelManager.isAppInForeground
        defer { LegacyModelManager.isAppInForeground = previous }
        try await withDelegate { context in
            Current.modelManager = LegacyModelManager()

            context.delegate.setupModels()

            #expect(LegacyModelManager.isAppInForeground() == (UIApplication.shared.applicationState == .active))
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
