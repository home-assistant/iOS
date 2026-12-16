import CoreLocation
import Foundation
import HAKit
import HAKit_Mocks
@testable import HomeAssistant
import PromiseKit
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// Covers the per-server connection screen, whose details section now carries the
/// "Understand Internal vs External URLs" row under the two URL rows.
@Suite(.sharedState)
@MainActor
struct ConnectionSettingsViewTests {
    @Test func serverConnectionScreen() async throws {
        try await assertServerConnectionScreen()
    }

    @Test func settingsSearchFindsReauthenticate() {
        #expect(ConnectionSettingsView.settingsSearchEntries.contains { $0.matches(searchQuery: "re-auth") })
    }

    /// Open hands the server to the coordinator; outside a window's Settings sheet that is the app-wide one.
    @Test func openingTheServerActivatesIt() async {
        let previousServers = Current.servers
        defer { Current.servers = previousServers }
        Current.servers = FakeServerManager(initial: 0)
        let server = Server.fake()
        let coordinator = MockAppCoordinator()
        Current.sceneManager.registerAppCoordinator(coordinator)

        await withCheckedContinuation { continuation in
            coordinator.onActivateServer = { continuation.resume() }
            ConnectionSettingsView(server: server).openServer()
        }

        #expect(coordinator.activatedServers.map(\.identifier) == [server.identifier])
    }

    /// While a Re-authenticate runs, its row shows progress instead of the button title.
    @Test func serverConnectionScreenWhileReauthenticating() async throws {
        let reauthentication = ServerReauthenticationModel()
        // The sign in stays on its first step, so the row stays busy without presenting anything.
        reauthentication.reauthenticator.clientCertificateRequirement = { _ in Promise<Bool>.pending().promise }
        try await assertServerConnectionScreen(reauthentication: reauthentication) { server in
            reauthentication.reauthenticate(server, using: .external)
        }
    }

    private func assertServerConnectionScreen(
        reauthentication: ServerReauthenticationModel? = nil,
        prepare: (Server) -> Void = { _ in },
        testName: String = #function
    ) async throws {
        let info = ServerInfo(
            name: "Test Server",
            connection: .init(
                externalURL: URL(string: "https://external.example.com"),
                internalURL: URL(string: "http://internal.example.com:8123"),
                cloudhookURL: nil,
                remoteUIURL: nil,
                webhookID: "webhook-id",
                webhookSecret: nil,
                internalSSIDs: ["MyWifi"],
                internalHardwareAddresses: nil,
                isLocalPushEnabled: false,
                securityExceptions: .init(),
                connectionAccessSecurityLevel: .mostSecure
            ),
            token: .init(accessToken: "token", refreshToken: "refresh", expiration: Date()),
            version: "2024.1"
        )
        let server = Server.fake(identifier: .init(rawValue: "test-server"), initial: info)

        let previousServers = Current.servers
        let previousDeviceName = Current.device.deviceName
        defer {
            Current.servers = previousServers
            Current.device.deviceName = previousDeviceName
        }
        Current.servers = FakeServerManager(initial: 0)
        // The Device Name row falls back to this device's name, which differs per machine.
        Current.device.deviceName = { "iPhone" }

        prepare(server)

        assertLightDarkSnapshots(
            of: NavigationView { ConnectionSettingsView(server: server, reauthentication: reauthentication) },
            drawHierarchyInKeyWindow: true,
            // Taller than a device so the whole details section is captured, not only the part
            // that fits above the fold.
            layout: .fixed(width: 390, height: 2600),
            testName: testName
        )
    }

    @Test func searchFindsRegisteringAsANewDevice() {
        let titles = ConnectionSettingsView.settingsSearchEntries.map(\.title)
        #expect(titles.contains(L10n.Settings.ConnectionSection.RegisterAsNewDevice.title))
    }

    // MARK: - Driving the screen

    private enum Sections {
        static let privacy = 2
        static let status = 3
        static let delete = 6
    }

    private func makeServer(locked: Bool, withURL: Bool) -> Server {
        let info = ServerInfo(
            name: "Driven Server",
            connection: .init(
                externalURL: withURL ? URL(string: "https://external.example.com") : nil,
                internalURL: nil,
                cloudhookURL: nil,
                remoteUIURL: nil,
                webhookID: "webhook-id",
                webhookSecret: nil,
                internalSSIDs: nil,
                internalHardwareAddresses: nil,
                isLocalPushEnabled: false,
                securityExceptions: .init(),
                connectionAccessSecurityLevel: .mostSecure
            ),
            token: .init(accessToken: "token", refreshToken: "refresh", expiration: Date()),
            version: locked ? "2021.1" : "2024.1"
        )
        return Server.fake(identifier: .init(rawValue: "driven-\(UUID().uuidString)"), initial: info)
    }

    /// Picking a privacy option stores it and closes the picker. A core too old for optional GPS
    /// keeps the location choice locked and explains why.
    @Test(arguments: [false, true])
    func privacyPickersStoreTheChoice(locked: Bool) async throws {
        let previousServers = Current.servers
        let previousRunner = Current.backgroundTask
        defer {
            Current.servers = previousServers
            Current.backgroundTask = previousRunner
        }
        Current.servers = FakeServerManager(initial: 0)
        Current.backgroundTask = OutOfTimeBackgroundTaskRunner()
        let server = makeServer(locked: locked, withURL: false)

        let driver = await SwiftUIScreenDriver.show(ConnectionSettingsView(server: server))
        defer { driver.close() }

        try await #require(driver.push(IndexPath(item: 0, section: Sections.privacy)))
        #expect(driver.rows.count == ServerLocationPrivacy.allCases.count)
        await driver.tapRow(IndexPath(item: 1, section: 0))
        if locked {
            await driver.pop()
        } else {
            await #expect(driver.waitUntil { driver.depth == 1 })
            #expect(server.info.setting(for: .locationPrivacy) == ServerLocationPrivacy.zoneOnly)
        }

        try await #require(driver.push(IndexPath(item: 1, section: Sections.privacy)))
        await driver.tapRow(IndexPath(item: 1, section: 0))
        await #expect(driver.waitUntil { driver.depth == 1 })
        #expect(server.info.setting(for: .sensorPrivacy) == ServerSensorPrivacy.none)
    }

    /// The websocket row reads each connection state; tapping it or Delete only raises a prompt, and
    /// a server another device registered offers to replace that device.
    @Test func statusRowsFollowTheConnection() async throws {
        let previousServers = Current.servers
        let prefs = Current.settingsStore.prefs
        let previousVendorID = Current.device.identifierForVendor
        let keys = [
            SettingsStore.integrationDeviceIDKey,
            SettingsStore.integrationDeviceIDOwnerKey,
            SettingsStore.registrationRecordsKey,
            RegistrationOwnership.earlierRegistrationsAdoptedKey,
        ]
        let previousValues = keys.map { prefs.object(forKey: $0) }
        let servers = FakeServerManager(initial: 0)
        Current.servers = servers
        let server = servers.add(identifier: .init(rawValue: "connected-\(UUID().uuidString)"), serverInfo: .fake())
        let api = HomeAssistantAPI(server: server)
        let connection = HAMockConnection()
        api.connection = connection
        Current.setCachedApi(api, for: server.identifier)
        defer {
            connection.pendingRequests.removeAll()
            connection.pendingSubscriptions.removeAll()
            Current.resetAPICache(for: [server.identifier])
            Current.servers = previousServers
            Current.device.identifierForVendor = previousVendorID
            for (key, value) in zip(keys, previousValues) {
                prefs.set(value, forKey: key)
            }
        }
        Current.device.identifierForVendor = { "this-device" }
        prefs.set(true, forKey: RegistrationOwnership.earlierRegistrationsAdoptedKey)
        Current.settingsStore.setRegistrationRecord(
            RegistrationRecord(current: RegistrationIdentity(
                deviceID: Current.settingsStore.integrationDeviceID,
                ownerVendorID: "other-device"
            )),
            for: server.identifier
        )

        let driver = await SwiftUIScreenDriver.show(ConnectionSettingsView(server: server))
        defer { driver.close() }

        let states: [HAConnectionState] = [
            .authenticating,
            .ready(version: "2024.1"),
            .disconnected(reason: .waitingToReconnect(
                lastError: URLError(.timedOut),
                atLatest: Date(),
                retryCount: 2
            )),
            .disconnected(reason: .rejected),
            .connecting,
        ]
        for state in states {
            connection.setState(state, waitForQueue: false)
            await driver.settle()
        }
        await driver.tapRow(IndexPath(item: 0, section: Sections.status))
        await driver.dismissPresented()
        await driver.tapRow(IndexPath(item: 0, section: Sections.delete))
        await driver.dismissPresented()
        // Registering anew and replacing the other device share the registration section.
        #expect(driver.rowCount(inSection: Sections.delete - 1) == 2)
    }

    /// Share hands the invitation link to a share sheet, recorded on the window's root.
    @Test func shareOffersTheInvitationLink() async throws {
        let previousServers = Current.servers
        defer { Current.servers = previousServers }
        Current.servers = FakeServerManager(initial: 0)
        let server = makeServer(locked: false, withURL: true)
        defer { Current.resetAPICache(for: [server.identifier]) }

        let screen = await RecordingScreen.show(NavigationStack { ConnectionSettingsView(server: server) })
        defer { screen.close() }

        let shared = await screen.waitUntil(timeout: 5) {
            for item in screen.barButtons where item.menu == nil {
                if let action = item.action {
                    UIApplication.shared.sendAction(action, to: item.target, from: item, for: nil)
                }
            }
            return !screen.presented(UIActivityViewController.self).isEmpty
        }
        #expect(shared)
    }

    // MARK: - Menus, sheets and confirmations

    /// A server whose addresses point at a closed loopback port, so nothing the screen starts can
    /// reach a real Home Assistant.
    private func loopbackServer(
        in servers: FakeServerManager,
        internalURL: Bool,
        externalURL: Bool
    ) -> Server {
        var info = ServerInfo.fake()
        info.remoteName = "Loopback Server"
        info.connection.set(address: internalURL ? URL(string: "http://127.0.0.1:9/internal") : nil, for: .internal)
        info.connection.set(address: externalURL ? URL(string: "http://127.0.0.1:9/external") : nil, for: .external)
        info.connection.connectionAccessSecurityLevel = .mostSecure
        return servers.add(identifier: .init(rawValue: "loopback-\(UUID().uuidString)"), serverInfo: info)
    }

    /// Runs `body` with `server`'s API answering from a mock connection instead of the network.
    private func withMockConnection(
        for server: Server,
        _ body: () async throws -> Void
    ) async rethrows {
        let api = HomeAssistantAPI(server: server)
        let connection = HAMockConnection()
        api.connection = connection
        Current.setCachedApi(api, for: server.identifier)
        defer {
            connection.pendingRequests.removeAll()
            connection.pendingSubscriptions.removeAll()
            Current.resetAPICache(for: [server.identifier])
        }
        try await body()
    }

    /// Each URL pill's menu copies the address it shows and opens that address's editor.
    @Test func urlPillMenusCopyAndEdit() async throws {
        let previousServers = Current.servers
        defer { Current.servers = previousServers }
        let servers = FakeServerManager(initial: 0)
        Current.servers = servers
        let server = loopbackServer(in: servers, internalURL: true, externalURL: true)

        try await withMockConnection(for: server) {
            let driver = await SwiftUIScreenDriver.show(ConnectionSettingsView(server: server))
            defer { driver.close() }

            var pills: [UIButton] = []
            for button in driver.menuButtonsInViewOrder {
                if await driver.menuItemTitles(of: button) == [L10n.editLabel, L10n.copyLabel] {
                    pills.append(button)
                }
            }
            try #require(pills.count == 2)

            for (pill, address) in zip(pills, ["http://127.0.0.1:9/internal", "http://127.0.0.1:9/external"]) {
                UIPasteboard.general.string = ""
                try await #require(driver.chooseMenuItem(L10n.copyLabel, in: pill))
                #expect(UIPasteboard.general.string == address)

                try await #require(driver.chooseMenuItem(L10n.editLabel, in: pill))
                await #expect(driver.waitUntil { driver.presented != nil })
                await driver.dismissPresented()
            }
        }
    }

    /// The pencil's menu edits each detail: names in an alert that saves what was typed, addresses in
    /// their editor sheets.
    @Test func editMenuEditsEachDetail() async throws {
        let previousServers = Current.servers
        let previousDeviceName = Current.device.deviceName
        defer {
            Current.servers = previousServers
            Current.device.deviceName = previousDeviceName
        }
        Current.device.deviceName = { "iPhone" }
        let servers = FakeServerManager(initial: 0)
        Current.servers = servers
        let server = loopbackServer(in: servers, internalURL: false, externalURL: true)

        try await withMockConnection(for: server) {
            let driver = await SwiftUIScreenDriver.show(ConnectionSettingsView(server: server))
            defer { driver.close() }

            var editMenu: UIButton?
            for button in driver.menuButtonsInViewOrder {
                let titles = await driver.menuItemTitles(of: button)
                if titles.contains(ServerDetailsRowView.EditOption.locationName.title) {
                    editMenu = button
                }
            }
            let menu = try #require(editMenu)

            try await #require(driver.chooseMenuItem(ServerDetailsRowView.EditOption.deviceName.title, in: menu))
            await #expect(driver.waitUntil { driver.alert != nil })
            let field = try #require(driver.alert?.textFields?.first)
            field.text = "Kitchen iPad"
            field.sendActions(for: .editingChanged)
            await driver.settle()
            await driver.tapAlertButton(L10n.saveLabel)
            await #expect(driver.waitUntil { server.info.setting(for: .overrideDeviceName) == "Kitchen iPad" })

            for option in [ServerDetailsRowView.EditOption.internalURL, .externalURL] {
                try await #require(driver.chooseMenuItem(option.title, in: menu))
                await #expect(driver.waitUntil { driver.presented != nil })
                await driver.dismissPresented()
            }
        }
    }

    /// Records refresh requests instead of updating the app database.
    private final class RecordingDatabaseUpdater: AppDatabaseUpdaterProtocol {
        private(set) var updated: [Identifier<Server>] = []

        func stop() {}

        func update(server: Server, forceUpdate: Bool, showProgress: Bool) {
            updated.append(server.identifier)
        }
    }

    /// With a usable address, Sync asks for the server's entities, areas and the rest again.
    @Test func syncRefreshesTheServer() async throws {
        let previousServers = Current.servers
        let previousUpdater = Current.appDatabaseUpdater
        defer {
            Current.servers = previousServers
            Current.appDatabaseUpdater = previousUpdater
        }
        let updater = RecordingDatabaseUpdater()
        Current.appDatabaseUpdater = updater
        let servers = FakeServerManager(initial: 0)
        Current.servers = servers
        let server = loopbackServer(in: servers, internalURL: false, externalURL: true)

        try await withMockConnection(for: server) {
            let driver = await SwiftUIScreenDriver.show(ConnectionSettingsView(server: server))
            defer { driver.close() }

            try await #require(driver.tapButton(titled: L10n.Settings.ConnectionSection.syncServer))
            #expect(updater.updated == [server.identifier])
        }
    }

    /// With addresses but none usable right now, Troubleshoot opens the explanation of how the
    /// server is reached.
    @Test func troubleshootingExplainsHowTheServerIsReached() async throws {
        let previousServers = Current.servers
        defer { Current.servers = previousServers }
        let servers = FakeServerManager(initial: 0)
        Current.servers = servers
        // An http internal URL away from the home network leaves the server with no URL to use.
        let server = loopbackServer(in: servers, internalURL: true, externalURL: false)
        try #require(Current.api(for: server) == nil)

        let driver = await SwiftUIScreenDriver.show(ConnectionSettingsView(server: server))
        defer { driver.close() }

        try await #require(driver.tapButton(titled: L10n.Settings.ConnectionSection.troubleshooting))
        await #expect(driver.waitUntil { driver.presented != nil })
        await driver.dismissPresented()
    }

    /// The websocket row's alert copies the details of the connection state.
    @Test func websocketDetailsCanBeCopied() async throws {
        let previousServers = Current.servers
        defer { Current.servers = previousServers }
        let servers = FakeServerManager(initial: 0)
        Current.servers = servers
        let server = loopbackServer(in: servers, internalURL: false, externalURL: true)

        try await withMockConnection(for: server) {
            let driver = await SwiftUIScreenDriver.show(ConnectionSettingsView(server: server))
            defer { driver.close() }
            let connection = try #require(Current.api(for: server)?.connection as? HAMockConnection)
            connection.setState(.disconnected(reason: .rejected), waitForQueue: false)
            await driver.settle()

            UIPasteboard.general.string = ""
            await driver.tapRow(IndexPath(item: 0, section: Sections.status))
            await #expect(driver.waitUntil { driver.alert != nil })
            await driver.tapAlertButton(L10n.copyLabel)
            #expect(
                UIPasteboard.general.string == L10n.Settings.ConnectionSection.Websocket.Status.Rejected.title
            )
        }
    }

    /// Confirming Delete removes the server from the app and closes its screen.
    @Test func confirmingDeleteRemovesTheServerAndClosesTheScreen() async throws {
        let previousServers = Current.servers
        let previousObservation = Current.onboardingObservation
        defer {
            Current.servers = previousServers
            Current.onboardingObservation = previousObservation
        }
        // Deleting the last server asks for onboarding; nobody listens to this one.
        Current.onboardingObservation = .init()
        let servers = FakeServerManager(initial: 0)
        Current.servers = servers
        let server = loopbackServer(in: servers, internalURL: false, externalURL: true)

        try await withMockConnection(for: server) {
            let driver = await SwiftUIScreenDriver.show(List {
                NavigationLink("Server") { ConnectionSettingsView(server: server) }
            })
            defer { driver.close() }
            try await #require(driver.push(IndexPath(item: 0, section: 0)))

            await driver.tapRow(IndexPath(item: 0, section: Sections.delete))
            await #expect(driver.waitUntil { driver.alert != nil })
            await driver.tapAlertButton(L10n.Settings.ConnectionSection.DeleteServer.title)

            // Deleting takes at least three seconds so the progress is seen.
            await #expect(driver.waitUntil(timeout: 30) { servers.all.isEmpty && driver.depth == 1 })
        }
    }
}

/// Fails every background task at once, without running the work it wraps, so a privacy change
/// does not send a location update.
private final class OutOfTimeBackgroundTaskRunner: HomeAssistantBackgroundTaskRunner {
    func callAsFunction<PromiseValue>(
        withName name: String,
        requiringAssertion: Bool,
        wrapping: (TimeInterval?) -> Promise<PromiseValue>
    ) -> Promise<PromiseValue> {
        Promise(error: BackgroundTaskError.outOfTime)
    }
}
