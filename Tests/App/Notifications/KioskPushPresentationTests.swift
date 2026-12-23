import Combine
import GRDB
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing
import UserNotifications

// Serialized: the toast assertions read `ToastPresenter.shared`, which is a singleton these tests
// would otherwise race each other over.
@Suite(.sharedState)
struct KioskPushPresentationTests {
    @MainActor
    @Test func ignoresMessagesThatAreNotKioskCommands() throws {
        try withKiosk(settings: KioskSettings()) { manager in
            let options = manager.kioskPushPresentationOptions(
                for: request(identifier: "notification-1", body: "Motion detected")
            )

            #expect(options == nil)
        }
    }

    @MainActor
    @Test func ignoresKioskCommandsWhileRemoteCommandsAreRefused() throws {
        let commands = ScreensaverCommandRecorder()
        try withKiosk(settings: KioskSettings(acceptRemoteCommands: false)) { manager in
            commands.record()
            let options = manager.kioskPushPresentationOptions(
                for: request(identifier: "notification-1", body: "kiosk_show_screensaver")
            )

            #expect(options == nil)
            #expect(commands.received.isEmpty)
        }
    }

    @MainActor
    @Test func fallsBackToTheDefaultPresentationForAnUnknownKioskCommand() throws {
        try withKiosk(settings: KioskSettings()) { manager in
            let options = manager.kioskPushPresentationOptions(
                for: request(identifier: "notification-1", body: "kiosk_teleport")
            )

            #expect(options == nil)
        }
    }

    @available(iOS 18, *)
    @MainActor
    @Test func runsTheCommandAndConfirmsItWithAToast() async throws {
        ToastPresenter.shared.hideCurrent()
        let commands = ScreensaverCommandRecorder()
        try withKiosk(settings: KioskSettings()) { manager in
            commands.record()
            let options = manager.kioskPushPresentationOptions(
                for: request(identifier: "confirmed-command", body: "kiosk_show_screensaver")
            )

            #expect(commands.received == [.show])
            // No banner: a kiosk command is an instruction, not something to read.
            let presentation = try #require(options)
            #expect(presentation.isEmpty)
        }

        try await waitForToast(id: "confirmed-command")
        #expect(ToastPresenter.shared.toast?.id == "confirmed-command")
        #expect(ToastPresenter.shared.toast?.title == L10n.Kiosk.PushCommand.showScreensaver)
        ToastPresenter.shared.hideCurrent()
    }

    /// The brightness command goes through the environment's hook rather than the main screen, so
    /// it reaches whichever screen the app is on and stays testable.
    @available(iOS 18, *)
    @MainActor
    @Test func setsTheScreenBrightnessThroughTheEnvironment() async throws {
        ToastPresenter.shared.hideCurrent()
        let previousSet = Current.setScreenBrightness
        defer { Current.setScreenBrightness = previousSet }
        var brightness: CGFloat?
        Current.setScreenBrightness = { brightness = $0 }

        try withKiosk(settings: KioskSettings()) { manager in
            let options = manager.kioskPushPresentationOptions(
                for: request(identifier: "brightness", body: "kiosk_set_brightness", userInfo: ["level": 0.4])
            )
            #expect(options != nil)
        }

        // The level is applied from a main-queue hop after the command runs.
        for _ in 0 ..< 100 where brightness == nil {
            try await Task.sleep(for: .milliseconds(10))
        }
        let applied = try #require(brightness)
        #expect(abs(applied - 0.4) < 0.001)
        ToastPresenter.shared.hideCurrent()
    }

    @available(iOS 18, *)
    @MainActor
    @Test func runsTheCommandWithoutAToastWhenConfirmationsAreDisabled() async throws {
        ToastPresenter.shared.hideCurrent()
        let commands = ScreensaverCommandRecorder()
        try withKiosk(settings: KioskSettings(showRemoteCommandConfirmations: false)) { manager in
            commands.record()
            let options = manager.kioskPushPresentationOptions(
                for: request(identifier: "silent-command", body: "kiosk_show_screensaver")
            )

            // The command still ran and the banner is still suppressed; only the toast is skipped.
            #expect(commands.received == [.show])
            let presentation = try #require(options)
            #expect(presentation.isEmpty)
        }

        // Give a toast that should never come the same window the confirmed one needs to arrive in.
        try await Task.sleep(for: .milliseconds(500))
        #expect(ToastPresenter.shared.toast?.id != "silent-command")
    }

    @available(iOS 18, *)
    @MainActor
    @Test func suppressesUnsupportedHardwareCommandsOnMacWithoutRunningOrToasting() async throws {
        ToastPresenter.shared.hideCurrent()
        let previousCatalyst = Current.isCatalyst
        let previousSetBrightness = Current.setScreenBrightness
        defer {
            Current.isCatalyst = previousCatalyst
            Current.setScreenBrightness = previousSetBrightness
            ToastPresenter.shared.hideCurrent()
        }

        Current.isCatalyst = true
        var appliedBrightness: CGFloat?
        Current.setScreenBrightness = { appliedBrightness = $0 }

        try withKiosk(settings: KioskSettings(acceptRemoteCommands: true)) { manager in
            let brightnessOptions = manager.kioskPushPresentationOptions(
                for: request(identifier: "mac-brightness", body: "kiosk_set_brightness", userInfo: ["level": 0.4])
            )
            let volumeOptions = manager.kioskPushPresentationOptions(
                for: request(identifier: "mac-volume", body: "kiosk_set_volume", userInfo: ["volume": 0.5])
            )

            let brightnessPresentation = try #require(brightnessOptions)
            let volumePresentation = try #require(volumeOptions)
            #expect(brightnessPresentation.isEmpty)
            #expect(volumePresentation.isEmpty)
        }

        try await Task.sleep(for: .milliseconds(200))
        #expect(appliedBrightness == nil)
        #expect(ToastPresenter.shared.toast == nil)
    }

    @available(iOS 18, *)
    @MainActor
    @Test func runsSupportedKioskCommandsOnMac() async throws {
        ToastPresenter.shared.hideCurrent()
        let previousCatalyst = Current.isCatalyst
        defer {
            Current.isCatalyst = previousCatalyst
            ToastPresenter.shared.hideCurrent()
        }

        Current.isCatalyst = true
        let commands = ScreensaverCommandRecorder()
        try withKiosk(settings: KioskSettings(acceptRemoteCommands: true)) { manager in
            commands.record()
            let options = manager.kioskPushPresentationOptions(
                for: request(identifier: "mac-screensaver", body: "kiosk_show_screensaver")
            )

            #expect(commands.received == [.show])
            let presentation = try #require(options)
            #expect(presentation.isEmpty)
        }

        try await waitForToast(id: "mac-screensaver")
        #expect(ToastPresenter.shared.toast?.id == "mac-screensaver")
    }

    @available(iOS 18, *)
    @MainActor
    @Test func localPushSuppressionHandlesSupportedAndSuppressesUnsupportedCommandsOnMac() async throws {
        ToastPresenter.shared.hideCurrent()
        let previousCatalyst = Current.isCatalyst
        let previousSetBrightness = Current.setScreenBrightness
        let previousServers = Current.servers
        defer {
            Current.isCatalyst = previousCatalyst
            Current.setScreenBrightness = previousSetBrightness
            Current.servers = previousServers
            ToastPresenter.shared.hideCurrent()
        }

        Current.isCatalyst = true
        Current.servers = FakeServerManager()
        var appliedBrightness: CGFloat?
        Current.setScreenBrightness = { appliedBrightness = $0 }
        let commands = ScreensaverCommandRecorder()
        // Unregistered fixture with no active URL or webhook ID so `LocalPushManager` never constructs
        // or caches a real `HomeAssistantAPI` or starts a subscription.
        let fakeServer = Server.fake { info in
            info.connection = ConnectionInfo(
                externalURL: nil,
                internalURL: nil,
                cloudhookURL: nil,
                remoteUIURL: nil,
                webhookID: "",
                webhookSecret: nil,
                internalSSIDs: nil,
                internalHardwareAddresses: nil,
                isLocalPushEnabled: false,
                securityExceptions: .init(),
                connectionAccessSecurityLevel: .undefined
            )
        }
        let localPush = LocalPushManager(server: fakeServer)
        defer { localPush.invalidate() }
        #expect(Current.cachedApis[fakeServer.identifier] == nil)

        try withKiosk(settings: KioskSettings(acceptRemoteCommands: true)) { manager in
            commands.record()

            let screensaverContent = UNMutableNotificationContent()
            screensaverContent.body = "kiosk_show_screensaver"
            let suppressedSupported = manager.localPushManager(
                localPush,
                shouldSuppressNotification: screensaverContent,
                identifier: "local-mac-screensaver"
            )
            #expect(suppressedSupported)
            #expect(commands.received == [.show])

            let brightnessContent = UNMutableNotificationContent()
            brightnessContent.body = "kiosk_set_brightness"
            brightnessContent.userInfo = ["level": 0.4]
            let suppressedUnsupported = manager.localPushManager(
                localPush,
                shouldSuppressNotification: brightnessContent,
                identifier: "local-mac-brightness"
            )
            #expect(suppressedUnsupported)

            let alertContent = UNMutableNotificationContent()
            alertContent.body = "Motion detected"
            let suppressedAlert = manager.localPushManager(
                localPush,
                shouldSuppressNotification: alertContent,
                identifier: "local-mac-alert"
            )
            #expect(!suppressedAlert)
        }

        try await waitForToast(id: "local-mac-screensaver")
        #expect(ToastPresenter.shared.toast?.id == "local-mac-screensaver")
        #expect(appliedBrightness == nil)
    }

    /// Collects the screensaver commands the kiosk is asked to run, which is how these tests see
    /// whether a push command executed, confirmed on screen or not.
    private final class ScreensaverCommandRecorder {
        private(set) var received: [KioskScreensaverCommand] = []
        private var cancellable: AnyCancellable?

        func record() {
            cancellable = Current.kiosk.screensaverCommandPublisher.sink { [weak self] command in
                self?.received.append(command)
            }
        }
    }

    private func request(
        identifier: String,
        body: String,
        userInfo: [AnyHashable: Any] = [:]
    ) -> UNNotificationRequest {
        let content = UNMutableNotificationContent()
        content.body = body
        content.userInfo = userInfo
        return UNNotificationRequest(identifier: identifier, content: content, trigger: nil)
    }

    /// The presentation path hands the toast to the presenter from a main-actor task, so it lands a hop
    /// later than the call returns. Sleeping yields the main actor to that task; a run-loop spin does
    /// not, which is why this waits rather than spins.
    @available(iOS 18, *)
    @MainActor
    private func waitForToast(id: String?) async throws {
        for _ in 0 ..< 100 {
            if ToastPresenter.shared.toast?.id == id {
                return
            }
            try await Task.sleep(for: .milliseconds(20))
        }
    }

    /// Points `Current.kiosk` at `settings` through a fresh in-memory database. Stays synchronous so
    /// the swapped globals are never held across a suspension, where a parallel test could read them.
    @MainActor
    private func withKiosk(settings: KioskSettings, _ body: (NotificationManager) throws -> Void) throws {
        let previousDatabase = Current.database
        let previousKiosk = Current.kiosk
        let previousSensors = Current.sensors
        defer {
            Current.database = previousDatabase
            Current.kiosk = previousKiosk
            Current.sensors = previousSensors
        }

        Current.sensors = SensorContainer()
        let database = try DatabaseQueue()
        try KioskSettingsTable().createIfNeeded(database: database)
        try database.write { db in
            try settings.insert(db, onConflict: .replace)
        }
        Current.database = { database }
        Current.kiosk = KioskModeManager()

        try body(NotificationManager())
    }
}
