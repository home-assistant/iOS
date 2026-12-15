import Foundation
@testable import HomeAssistant
import Intents
import PromiseKit
@testable import Shared
import SharedTesting
import Testing
import UIKit
import UserNotifications

/// The parts of the test host's own `AppDelegate` that run after launch: the one-time migrations,
/// termination, background sessions and intents. The launch itself (Firebase, registration,
/// notification prompts) is never run again here.
@MainActor
@Suite(.isolatedEnvironment)
struct AppDelegateTests {
    private final class FakeUpdater: Updater {
        var supported = true
        var checks: [Bool] = []

        override var isSupported: Bool {
            supported
        }

        override func check(dueToUserInteraction: Bool) -> Promise<AvailableUpdate> {
            checks.append(dueToUserInteraction)
            return .init(error: Updater.UpdateError.unsupportedPlatform)
        }
    }

    private let suiteName = "AppDelegateTests.\(UUID().uuidString)"

    private func delegate() throws -> AppDelegate {
        try #require(AppDelegate.shared)
    }

    /// A settings store on a defaults suite of this test's own.
    private func installSettings() -> UserDefaults {
        let prefs = UserDefaults(suiteName: suiteName)!
        Current.settingsStore = SettingsStore(prefs: prefs)
        return prefs
    }

    private func loopbackServer(_ servers: FakeServerManager, _ identifier: String) -> Server {
        var info = ServerInfo.fake()
        info.connection.set(address: URL(string: "http://127.0.0.1:9"), for: .external)
        info.connection.isLocalPushEnabled = true
        return servers.add(identifier: .init(rawValue: identifier), serverInfo: info)
    }

    // MARK: - Migrations

    @Test func migrationsRunOnceForExistingInstalls() throws {
        let prefs = installSettings()
        defer { prefs.removePersistentDomain(forName: suiteName) }
        let servers = FakeServerManager()
        let first = loopbackServer(servers, "first")
        let second = loopbackServer(servers, "second")
        Current.servers = servers
        var gestures = Current.settingsStore.gestures
        gestures[.shake] = .openDebug
        Current.settingsStore.gestures = gestures

        try delegate().migrateIfNeeded()

        // Local push became opt-in: every server has it switched off once.
        #expect(first.info.connection.isLocalPushEnabled == false)
        #expect(second.info.connection.isLocalPushEnabled == false)
        #expect(Current.settingsStore.migratedOptInLocalPush)
        // Shaking no longer opens debug.
        #expect(Current.settingsStore.gestures[.shake] == HAGestureAction.none)
        #expect(Current.settingsStore.migratedShakeGestureToNone)
        // An install that already had a server keeps restoring the last page.
        #expect(Current.settingsStore.restoreLastURL)

        // Run again, the user's later choices stay as they are.
        first.update { $0.connection.isLocalPushEnabled = true }
        gestures[.shake] = .openDebug
        Current.settingsStore.gestures = gestures
        try delegate().migrateIfNeeded()
        #expect(first.info.connection.isLocalPushEnabled == true)
        #expect(Current.settingsStore.gestures[.shake] == .openDebug)
    }

    @Test func migrationsLeaveAFreshInstallOptedOut() throws {
        let prefs = installSettings()
        defer { prefs.removePersistentDomain(forName: suiteName) }
        Current.servers = FakeServerManager()

        try delegate().migrateIfNeeded()

        #expect(Current.settingsStore.restoreLastURL == false)
        #expect(Current.settingsStore.migratedOptInLocalPush)
        #expect(Current.settingsStore.migratedShakeGestureToNone)
    }

    // MARK: - Termination

    @Test func terminatingWarnsAboutForceClosingAndForgetsTheLastPage() throws {
        let prefs = installSettings()
        defer { prefs.removePersistentDomain(forName: suiteName) }
        Current.isCatalyst = false
        Current.settingsStore.forceCloseWarningEnabled = true
        Current.location.permissionStatus = { .authorizedAlways }
        Current.settingsStore.lastActiveURLPath = "/lovelace/kitchen"
        var requests: [UNNotificationRequest] = []
        Current.forceCloseWarningManager = ForceCloseWarningManager(addRequest: { requests.append($0) })

        try delegate().applicationWillTerminate(UIApplication.shared)

        #expect(requests.map(\.identifier) == [ForceCloseWarningManager.notificationIdentifier])
        #expect(Current.settingsStore.lastActiveURLPath == nil)
    }

    @Test func terminatingOnMacKeepsTheLastPage() throws {
        let prefs = installSettings()
        defer { prefs.removePersistentDomain(forName: suiteName) }
        Current.isCatalyst = true
        Current.settingsStore.lastActiveURLPath = "/lovelace/kitchen"
        var requests: [UNNotificationRequest] = []
        Current.forceCloseWarningManager = ForceCloseWarningManager(addRequest: { requests.append($0) })

        try delegate().applicationWillTerminate(UIApplication.shared)

        #expect(requests.isEmpty)
        #expect(Current.settingsStore.lastActiveURLPath == "/lovelace/kitchen")
    }

    // MARK: - Background sessions and intents

    @Test func backgroundEventsForAnUnknownSessionCompleteRightAway() throws {
        var completions = 0

        try delegate().application(
            UIApplication.shared,
            handleEventsForBackgroundURLSession: "not-a-webhook-session",
            completionHandler: { completions += 1 }
        )

        #expect(completions == 1)
    }

    @Test func focusStatusIntentsGetTheFocusHandler() throws {
        let handler = try delegate().application(UIApplication.shared, handlerFor: INShareFocusStatusIntent())

        #expect(handler is FocusStatusIntentHandler)
    }

    // MARK: - Scenes

    @Test func carPlayGetsTheCarPlayScene() {
        let configuration = AppDelegate.sceneConfiguration(role: .carTemplateApplication, activityTypes: [])

        #expect(configuration.name == SceneActivity.carPlay.configurationName)
    }

    @Test func aSceneOpenedForAnActivityGetsThatActivitysScene() {
        let configuration = AppDelegate.sceneConfiguration(
            role: .windowApplication,
            activityTypes: [SceneActivity.assist.activityIdentifier]
        )

        #expect(configuration.delegateClass == AssistWindowSceneDelegate.self)
    }

    /// The main window keeps its shipped configuration name, with the quick action forwarder.
    @Test func theMainWindowKeepsTheWebViewConfiguration() {
        let configuration = AppDelegate.sceneConfiguration(role: .windowApplication, activityTypes: [])

        #expect(configuration.role == .windowApplication)
        #expect(configuration.delegateClass == QuickActionWindowSceneDelegate.self)
    }

    // MARK: - Updates

    @Test func updatesAreNotCheckedWhereUnsupported() throws {
        let updater = FakeUpdater()
        updater.supported = false
        Current.updater = updater

        try delegate().checkForUpdate()

        #expect(updater.checks.isEmpty)
    }

    @Test func aLaunchUpdateCheckIsNotUserInitiated() throws {
        let updater = FakeUpdater()
        Current.updater = updater

        try delegate().checkForUpdate()

        #expect(updater.checks == [false])
    }
}
