import HAKit
import HAKit_Mocks
import OHHTTPStubs
import OHHTTPStubsSwift
import os
import PromiseKit
@testable import Shared
import UserNotifications
import XCTest

class ServerAlerterTests: XCTestCase {
    private var alerter: ServerAlerter!
    private var postedRequests: [UNNotificationRequest] = []
    private var schedulingError: Error?
    private var servers: [Server]!
    private var stubDescriptors: [HTTPStubsDescriptor] = []

    private func randomURL() -> URL {
        URL(string: "https://example.com/\(UUID().uuidString)")!
    }

    override func setUp() {
        super.setUp()
        postedRequests = []
        schedulingError = nil
        alerter = ServerAlerter(addRequest: { [unowned self] request, completion in
            postedRequests.append(request)
            completion(schedulingError)
        })

        let serverManager = FakeServerManager(initial: 1)
        servers = serverManager.all
        Current.servers = serverManager
    }

    private func setUp(userIsAdmin: Bool = true, response: Swift.Result<[ServerAlert], Error>) throws {
        Current.settingsStore.privacy.alerts = true

        let mock = HAMockConnection()
        Current.api(for: servers[0])?.connection = mock
        _ = mock.caches.user.once { _ in }

        let request = try XCTUnwrap(mock.pendingRequests.first)
        request.completion(.success(.dictionary(["id": "1", "is_admin": userIsAdmin])))

        let url = URL(string: "https://alerts.home-assistant.io/mobile.json")!
        stubDescriptors.append(stub(condition: { $0.url == url }, response: { _ in
            switch response {
            case let .success(value):
                let encoder = JSONEncoder()
                encoder.dateEncodingStrategy = .iso8601
                encoder.outputFormatting = .prettyPrinted
                return HTTPStubsResponse(
                    data: try! encoder.encode(value),
                    statusCode: 200,
                    headers: [:]
                )
            case let .failure(error):
                return HTTPStubsResponse(error: error)
            }
        }))
    }

    override func tearDown() {
        super.tearDown()
        for descriptor in stubDescriptors {
            HTTPStubs.removeStub(descriptor)
        }
    }

    func testPrivacyDisabledErrorDescription() {
        XCTAssertEqual(ServerAlerter.AlerterError.privacyDisabled.errorDescription, "<privacy disabled>")
    }

    func testEncoderSinceTestsRelyOnItsFormat() throws {
        let alert = ServerAlert(
            id: "id",
            date: Date(timeIntervalSince1970: 1_610_837_683),
            url: URL(string: "http://example.com")!,
            message: "Some message",
            adminOnly: false,
            ios: .init(min: .init(major: 100, minor: 1, patch: 0), max: nil),
            core: .init(min: nil, max: .init(major: 20, minor: 0, patch: nil))
        )
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        encoder.keyEncodingStrategy = .convertToSnakeCase
        let result = try String(data: encoder.encode(alert), encoding: .utf8)
        XCTAssertEqual(
            result,
            "{\"admin_only\":false,\"android\":{\"max\":null,\"min\":null},\"core\":{\"max\":\"20.0\",\"min\":null},\"date\":\"2021-01-16T22:54:43Z\",\"id\":\"id\",\"ios\":{\"max\":null,\"min\":\"100.1.0\"},\"message\":\"Some message\",\"url\":\"http:\\/\\/example.com\"}"
        )
    }

    func testNoAlerts() throws {
        try setUp(response: .success([]))
        XCTAssertThrowsError(try hang(alerter.check(dueToUserInteraction: false)))
    }

    func testAlertsDisabled() throws {
        try setUp(response: .success([]))

        Current.settingsStore.privacy.alerts = false

        XCTAssertThrowsError(try hang(alerter.check(dueToUserInteraction: false))) { error in
            XCTAssertEqual(error as? ServerAlerter.AlerterError, .privacyDisabled)
        }

        XCTAssertThrowsError(try hang(alerter.check(dueToUserInteraction: true))) { error in
            XCTAssertNotEqual(error as? ServerAlerter.AlerterError, .privacyDisabled)
        }
    }

    func testNoVersionedAlerts() throws {
        Current.clientVersion = { Version(major: 100, minor: 0, patch: 0) }

        try setUp(response: .success([
            ServerAlert(
                id: UUID().uuidString,
                date: Date(timeIntervalSinceNow: -100),
                url: randomURL(),
                message: "msg",
                adminOnly: false,
                ios: .init(min: nil, max: nil),
                core: .init(min: nil, max: nil)
            ),
        ]))
        XCTAssertThrowsError(try hang(alerter.check(dueToUserInteraction: false)))
    }

    func testEarlieriOSDoesntApply() throws {
        Current.clientVersion = { Version(major: 100, minor: 0, patch: 0) }

        try setUp(response: .success([
            ServerAlert(
                id: UUID().uuidString,
                date: Date(timeIntervalSinceNow: -100),
                url: randomURL(),
                message: "msg",
                adminOnly: false,
                ios: .init(min: .init(major: 50), max: .init(major: 99)),
                core: .init(min: nil, max: nil)
            ),
        ]))
        XCTAssertThrowsError(try hang(alerter.check(dueToUserInteraction: false)))
    }

    func testLateriOSDoesntApply() throws {
        Current.clientVersion = { Version(major: 100, minor: 0, patch: 0) }

        try setUp(response: .success([
            ServerAlert(
                id: UUID().uuidString,
                date: Date(timeIntervalSinceNow: -100),
                url: randomURL(),
                message: "msg",
                adminOnly: false,
                ios: .init(min: .init(major: 101), max: .init(major: 150)),
                core: .init(min: nil, max: nil)
            ),
        ]))
        XCTAssertThrowsError(try hang(alerter.check(dueToUserInteraction: false)))
    }

    func testMiddleiOSShouldApply() throws {
        Current.clientVersion = { Version(major: 100, minor: 0, patch: 0) }

        let alert = ServerAlert(
            id: UUID().uuidString,
            date: Date(timeIntervalSinceNow: -100),
            url: randomURL(),
            message: "msg",
            adminOnly: false,
            ios: .init(min: .init(major: 75), max: .init(major: 125)),
            core: .init(min: nil, max: nil)
        )

        try setUp(response: .success([alert]))
        XCTAssertEqual(try hang(alerter.check(dueToUserInteraction: false)), alert)
        // trying again should still work
        XCTAssertEqual(try hang(alerter.check(dueToUserInteraction: false)), alert)

        alerter.markShown(alert: alert)
        // shown once, so it shows on one more launch
        XCTAssertEqual(try hang(alerter.check(dueToUserInteraction: false)), alert)

        alerter.markShown(alert: alert)
        XCTAssertThrowsError(try hang(alerter.check(dueToUserInteraction: false)))
    }

    func testMiddleiOSShouldApplyButNotAdmin() throws {
        Current.clientVersion = { Version(major: 100, minor: 0, patch: 0) }

        let alert = ServerAlert(
            id: UUID().uuidString,
            date: Date(timeIntervalSinceNow: -100),
            url: randomURL(),
            message: "msg",
            adminOnly: true,
            ios: .init(min: .init(major: 75), max: .init(major: 125)),
            core: .init(min: nil, max: nil)
        )

        try setUp(userIsAdmin: false, response: .success([alert]))
        XCTAssertThrowsError(try hang(alerter.check(dueToUserInteraction: false)))
    }

    func testLowerBoundOnlyiOSShouldApply() throws {
        Current.clientVersion = { Version(major: 100, minor: 0, patch: 0) }

        let alert = ServerAlert(
            id: UUID().uuidString,
            date: Date(timeIntervalSinceNow: -100),
            url: randomURL(),
            message: "msg",
            adminOnly: false,
            ios: .init(min: .init(major: 75), max: nil),
            core: .init(min: nil, max: nil)
        )

        try setUp(response: .success([alert]))
        XCTAssertEqual(try hang(alerter.check(dueToUserInteraction: false)), alert)
        // trying again should still work
        XCTAssertEqual(try hang(alerter.check(dueToUserInteraction: false)), alert)

        alerter.markShown(alert: alert)
        // shown once, so it shows on one more launch
        XCTAssertEqual(try hang(alerter.check(dueToUserInteraction: false)), alert)

        alerter.markShown(alert: alert)
        XCTAssertThrowsError(try hang(alerter.check(dueToUserInteraction: false)))
    }

    func testLowerBoundOnlyiOSShouldntApply() throws {
        Current.clientVersion = { Version(major: 100, minor: 0, patch: 0) }

        let alert = ServerAlert(
            id: UUID().uuidString,
            date: Date(timeIntervalSinceNow: -100),
            url: randomURL(),
            message: "msg",
            adminOnly: false,
            ios: .init(min: .init(major: 125), max: nil),
            core: .init(min: nil, max: nil)
        )

        try setUp(response: .success([alert]))
        XCTAssertThrowsError(try hang(alerter.check(dueToUserInteraction: false)))
    }

    func testUpperBoundOnlyiOSShouldApply() throws {
        Current.clientVersion = { Version(major: 100, minor: 0, patch: 0) }

        let alert = ServerAlert(
            id: UUID().uuidString,
            date: Date(timeIntervalSinceNow: -100),
            url: randomURL(),
            message: "msg",
            adminOnly: false,
            ios: .init(min: nil, max: .init(major: 150)),
            core: .init(min: nil, max: nil)
        )

        try setUp(response: .success([alert]))
        XCTAssertEqual(try hang(alerter.check(dueToUserInteraction: false)), alert)
        // trying again should still work
        XCTAssertEqual(try hang(alerter.check(dueToUserInteraction: false)), alert)

        alerter.markShown(alert: alert)
        // shown once, so it shows on one more launch
        XCTAssertEqual(try hang(alerter.check(dueToUserInteraction: false)), alert)

        alerter.markShown(alert: alert)
        XCTAssertThrowsError(try hang(alerter.check(dueToUserInteraction: false)))
    }

    func testUpperBoundOnlyiOSShouldntApply() throws {
        Current.clientVersion = { Version(major: 100, minor: 0, patch: 0) }

        let alert = ServerAlert(
            id: UUID().uuidString,
            date: Date(timeIntervalSinceNow: -100),
            url: randomURL(),
            message: "msg",
            adminOnly: false,
            ios: .init(min: nil, max: .init(major: 99)),
            core: .init(min: nil, max: nil)
        )

        try setUp(response: .success([alert]))
        XCTAssertThrowsError(try hang(alerter.check(dueToUserInteraction: false)))
    }

    func testEarlierCoreDoesntApply() throws {
        servers[0].info.version = Version(major: 100, minor: 0, patch: 0)

        try setUp(response: .success([
            ServerAlert(
                id: UUID().uuidString,
                date: Date(timeIntervalSinceNow: -100),
                url: randomURL(),
                message: "msg",
                adminOnly: false,
                ios: .init(min: nil, max: nil),
                core: .init(min: .init(major: 50), max: .init(major: 99))
            ),
        ]))
        XCTAssertThrowsError(try hang(alerter.check(dueToUserInteraction: false)))
    }

    func testLaterCoreDoesntApply() throws {
        servers[0].info.version = Version(major: 100, minor: 0, patch: 0)

        try setUp(response: .success([
            ServerAlert(
                id: UUID().uuidString,
                date: Date(timeIntervalSinceNow: -100),
                url: randomURL(),
                message: "msg",
                adminOnly: false,
                ios: .init(min: nil, max: nil),
                core: .init(min: .init(major: 101), max: .init(major: 150))
            ),
        ]))
        XCTAssertThrowsError(try hang(alerter.check(dueToUserInteraction: false)))
    }

    func testMiddleCoreShouldApply() throws {
        servers[0].info.version = Version(major: 100, minor: 0, patch: 0)

        let alert = ServerAlert(
            id: UUID().uuidString,
            date: Date(timeIntervalSinceNow: -100),
            url: randomURL(),
            message: "msg",
            adminOnly: false,
            ios: .init(min: nil, max: nil),
            core: .init(min: .init(major: 75), max: .init(major: 125))
        )

        try setUp(response: .success([alert]))
        XCTAssertEqual(try hang(alerter.check(dueToUserInteraction: false)), alert)
        // trying again should still work
        XCTAssertEqual(try hang(alerter.check(dueToUserInteraction: false)), alert)

        alerter.markShown(alert: alert)
        // shown once, so it shows on one more launch
        XCTAssertEqual(try hang(alerter.check(dueToUserInteraction: false)), alert)

        alerter.markShown(alert: alert)
        XCTAssertThrowsError(try hang(alerter.check(dueToUserInteraction: false)))
    }

    func testMultipleApplyGivesFirst() throws {
        servers[0].info.version = Version(major: 100, minor: 0, patch: 0)
        Current.clientVersion = { Version(major: 100, minor: 0, patch: 0) }

        let alerts = [
            ServerAlert(
                id: UUID().uuidString,
                date: Date(timeIntervalSinceNow: -100),
                url: randomURL(),
                message: "msg1",
                adminOnly: false,
                ios: .init(min: .init(major: 75), max: .init(major: 125)),
                core: .init(min: nil, max: nil)
            ),
            ServerAlert(
                id: UUID().uuidString,
                date: Date(timeIntervalSinceNow: -100),
                url: randomURL(),
                message: "msg2",
                adminOnly: false,
                ios: .init(min: nil, max: nil),
                core: .init(min: .init(major: 75), max: .init(major: 125))
            ),
        ]

        try setUp(response: .success(alerts))
        XCTAssertEqual(try hang(alerter.check(dueToUserInteraction: false)), alerts[0])
        alerter.markShown(alert: alerts[0])
        alerter.markShown(alert: alerts[0])
        XCTAssertEqual(try hang(alerter.check(dueToUserInteraction: false)), alerts[1])
    }

    func testErroredRequestsDoesntAlert() throws {
        let expectedError = URLError(.timedOut)
        try setUp(response: .failure(expectedError))
        XCTAssertThrowsError(try hang(alerter.check(dueToUserInteraction: false))) { error in
            XCTAssertEqual((error as? URLError)?.code, expectedError.code)
        }
    }

    private func server(_ name: String, _ version: Version, in manager: FakeServerManager) -> Server {
        manager.add(identifier: .init(rawValue: name), serverInfo: with(ServerInfo.fake()) {
            $0.remoteName = name
            $0.version = version
        })
    }

    private func coreAlert(maxCore: Version) -> ServerAlert {
        ServerAlert(
            id: UUID().uuidString,
            date: Date(),
            url: randomURL(),
            message: "Update now",
            adminOnly: false,
            ios: .init(min: nil, max: nil),
            core: .init(min: nil, max: maxCore)
        )
    }

    /// With more than one server, the notification says which of them the alert covers.
    func testTheNotificationNamesTheAffectedServersWhenThereAreSeveral() {
        let manager = FakeServerManager()
        let affectedVersion = Version(major: 2026, minor: 12, patch: 0)
        let servers = [
            server("Home", affectedVersion, in: manager),
            server("Cabin", affectedVersion, in: manager),
            server("Beach", Version(major: 2026, minor: 12, patch: 2), in: manager),
        ]
        let alert = coreAlert(maxCore: Version(major: 2026, minor: 12, patch: 1))

        let body = ServerAlerter.notificationBody(for: alert, servers: servers)

        XCTAssertEqual(
            body,
            L10n.Alerts.ServerAlert.bodyWithServers(
                ListFormatter.localizedString(byJoining: ["Home", "Cabin"]),
                "Update now"
            )
        )
        XCTAssertTrue(body.hasPrefix("(Home"), body)
        XCTAssertFalse(body.contains("Beach"), body)
    }

    /// With a single server there is no question which one it is, and an alert that covers none of the
    /// servers (only this app) names none.
    func testTheNotificationIsJustTheMessageOtherwise() {
        let manager = FakeServerManager()
        let affected = server("Home", Version(major: 2026, minor: 12, patch: 0), in: manager)
        let unaffected = server("Beach", Version(major: 2026, minor: 12, patch: 2), in: manager)
        let alert = coreAlert(maxCore: Version(major: 2026, minor: 12, patch: 1))

        XCTAssertEqual(ServerAlerter.notificationBody(for: alert, servers: [affected]), "Update now")
        XCTAssertEqual(ServerAlerter.notificationBody(for: alert, servers: [unaffected, unaffected]), "Update now")
    }

    /// The posted notification carries the servers' names.
    func testThePostedNotificationNamesTheAffectedServer() throws {
        let manager = FakeServerManager()
        _ = server("Home", Version(major: 2026, minor: 12, patch: 0), in: manager)
        _ = server("Beach", Version(major: 2026, minor: 12, patch: 2), in: manager)
        Current.servers = manager

        alerter.markShown(alert: coreAlert(maxCore: Version(major: 2026, minor: 12, patch: 1)))

        let request = try XCTUnwrap(postedRequests.first)
        XCTAssertEqual(request.content.body, L10n.Alerts.ServerAlert.bodyWithServers("Home", "Update now"))
    }

    func testTheFirstDisplayPostsTheAlertAsANotificationOnce() throws {
        let alert = ServerAlert(
            id: UUID().uuidString,
            date: Date(timeIntervalSinceNow: -100),
            url: randomURL(),
            message: "Update now",
            adminOnly: false,
            ios: .init(min: nil, max: nil),
            core: .init(min: nil, max: nil)
        )

        alerter.markShown(alert: alert)
        alerter.markShown(alert: alert)

        XCTAssertEqual(postedRequests.count, 1)
        let request = try XCTUnwrap(postedRequests.first)
        XCTAssertEqual(request.identifier, "server-alert-\(alert.id)")
        XCTAssertNil(request.trigger)
        XCTAssertEqual(request.content.body, "Update now")
        // Delivered quietly: the toast is what tells the user.
        XCTAssertEqual(request.content.interruptionLevel, .passive)
        XCTAssertNil(request.content.sound)
        XCTAssertEqual(ServerAlerter.notificationURL(from: request.content), alert.url)
    }

    func testANotificationThatFailedToScheduleIsTriedAgain() {
        let alert = ServerAlert(
            id: UUID().uuidString,
            date: Date(timeIntervalSinceNow: -100),
            url: randomURL(),
            message: "Update now",
            adminOnly: false,
            ios: .init(min: nil, max: nil),
            core: .init(min: nil, max: nil)
        )

        schedulingError = URLError(.unknown)
        alerter.markShown(alert: alert)
        schedulingError = nil
        alerter.markShown(alert: alert)
        alerter.markShown(alert: alert)

        XCTAssertEqual(postedRequests.count, 2)
    }

    /// An alert that names versions only for Android, or only ones this app cannot read, does not
    /// apply to everyone; one with no versions anywhere does.
    func testOnlyAnAlertWithoutVersionsAnywhereAppliesToAllVersions() throws {
        func decode(_ json: String) throws -> ServerAlert {
            try with(JSONDecoder()) {
                $0.dateDecodingStrategy = .iso8601
                $0.keyDecodingStrategy = .convertFromSnakeCase
            }.decode(ServerAlert.self, from: Data(json.utf8))
        }
        let base = #""id": "a", "date": "2026-12-11T00:00:00Z", "url": "https://example.com", "message": "m""#

        XCTAssertTrue(try decode("{\(base)}").appliesToAllVersions)
        XCTAssertTrue(
            try decode(#"{\#(base), "ios": {"min": null, "max": null}, "android": {"min": null, "max": null}}"#)
                .appliesToAllVersions
        )
        XCTAssertFalse(try decode(#"{\#(base), "android": {"min": null, "max": "2026.1.0"}}"#).appliesToAllVersions)
        XCTAssertFalse(
            try decode(#"{\#(base), "android": {"min": "not a version", "max": null}}"#)
                .appliesToAllVersions
        )
        XCTAssertFalse(try decode(#"{\#(base), "core": {"min": null, "max": "2026.12.1"}}"#).appliesToAllVersions)
    }

    func testAnAlertAppliesToTheAppOrAnyServerInItsRange() {
        let alert = ServerAlert(
            id: "a",
            date: Date(),
            url: randomURL(),
            message: "m",
            adminOnly: false,
            ios: .init(min: .init(major: 75), max: .init(major: 125)),
            core: .init(min: nil, max: .init(major: 2026, minor: 12, patch: 1))
        )
        let app = Version(major: 100)
        let oldApp = Version(major: 50)
        let oldCore = Version(major: 2026, minor: 12, patch: 1)
        let newCore = Version(major: 2026, minor: 12, patch: 2)

        XCTAssertTrue(alert.applies(toAppVersion: app, serverVersions: []))
        XCTAssertTrue(alert.applies(toAppVersion: oldApp, serverVersions: [newCore, oldCore]))
        XCTAssertFalse(alert.applies(toAppVersion: oldApp, serverVersions: [newCore]))
        XCTAssertFalse(alert.appliesToAllVersions)
    }

    /// At launch the network information is not loaded yet, so a server reached only through its
    /// internal URL has no API. The check refreshes it before asking whether the user is an admin;
    /// without that, admin-only alerts never showed at launch.
    func testAdminOnlyAlertsShowForAServerOnlyReachableOnceTheNetworkIsKnown() throws {
        let previousLastKnown = Current.connectivity.lastKnownNetworkState
        let previousRefresh = Current.connectivity.refreshNetworkInformation
        defer {
            Current.connectivity.lastKnownNetworkState = previousLastKnown
            Current.connectivity.refreshNetworkInformation = previousRefresh
        }
        let home = NetworkState(ssid: "Home")
        servers[0].info.version = Version(major: 100, minor: 0, patch: 0)
        servers[0].info.connection = ConnectionInfo(
            externalURL: nil,
            internalURL: URL(string: "http://homeassistant.invalid:8123"),
            cloudhookURL: nil,
            remoteUIURL: nil,
            webhookID: "webhook-id",
            webhookSecret: nil,
            internalSSIDs: ["Home"],
            internalHardwareAddresses: nil,
            isLocalPushEnabled: false,
            securityExceptions: .init(),
            // An http internal URL is only used on the home network.
            connectionAccessSecurityLevel: .mostSecure
        )
        let alert = ServerAlert(
            id: UUID().uuidString,
            date: Date(timeIntervalSinceNow: -100),
            url: randomURL(),
            message: "msg",
            adminOnly: true,
            ios: .init(min: nil, max: nil),
            core: .init(min: .init(major: 75), max: .init(major: 125))
        )
        // The server's API and its user are set up while it is reachable.
        Current.connectivity.lastKnownNetworkState = { home }
        try setUp(response: .success([alert]))

        // A cold launch: nothing is known about the network until it is refreshed.
        Current.connectivity.lastKnownNetworkState = { NetworkState() }
        XCTAssertNil(Current.api(for: servers[0]))
        Current.connectivity.refreshNetworkInformation = {
            Current.connectivity.lastKnownNetworkState = { home }
        }

        XCTAssertEqual(try hang(alerter.check(dueToUserInteraction: false)), alert)
    }

    /// A busy launch can outlast the network refresh, which then keeps knowing nothing about the network.
    /// The check tries again rather than deciding the user is not an admin on a server it never asked.
    func testAdminOnlyAlertsShowWhenTheNetworkIsOnlyKnownOnALaterRefresh() throws {
        let previousLastKnown = Current.connectivity.lastKnownNetworkState
        let previousRefresh = Current.connectivity.refreshNetworkInformation
        let previousInterval = ServerAlerter.networkRetryInterval
        defer {
            Current.connectivity.lastKnownNetworkState = previousLastKnown
            Current.connectivity.refreshNetworkInformation = previousRefresh
            ServerAlerter.networkRetryInterval = previousInterval
        }
        ServerAlerter.networkRetryInterval = 0.01
        let home = NetworkState(ssid: "Home")
        servers[0].info.version = Version(major: 100, minor: 0, patch: 0)
        servers[0].info.connection = ConnectionInfo(
            externalURL: nil,
            internalURL: URL(string: "http://homeassistant.invalid:8123"),
            cloudhookURL: nil,
            remoteUIURL: nil,
            webhookID: "webhook-id",
            webhookSecret: nil,
            internalSSIDs: ["Home"],
            internalHardwareAddresses: nil,
            isLocalPushEnabled: false,
            securityExceptions: .init(),
            connectionAccessSecurityLevel: .mostSecure
        )
        let alert = ServerAlert(
            id: UUID().uuidString,
            date: Date(timeIntervalSinceNow: -100),
            url: randomURL(),
            message: "msg",
            adminOnly: true,
            ios: .init(min: nil, max: nil),
            core: .init(min: .init(major: 75), max: .init(major: 125))
        )
        Current.connectivity.lastKnownNetworkState = { home }
        try setUp(response: .success([alert]))

        // The first refreshes time out and leave the network unknown; a later one learns it.
        Current.connectivity.lastKnownNetworkState = { NetworkState() }
        var refreshes = 0
        Current.connectivity.refreshNetworkInformation = {
            refreshes += 1
            if refreshes >= 3 {
                Current.connectivity.lastKnownNetworkState = { home }
            }
        }

        XCTAssertEqual(try hang(alerter.check(dueToUserInteraction: false)), alert)
    }

    /// With no server reachable the check stops trying once a server would have had to answer.
    func testAdminOnlyAlertsAreLeftOutWhenNoServerBecomesReachable() throws {
        let previousLastKnown = Current.connectivity.lastKnownNetworkState
        let previousRefresh = Current.connectivity.refreshNetworkInformation
        let previousInterval = ServerAlerter.networkRetryInterval
        let previousTimeout = ServerAlerter.networkRetryTimeout
        defer {
            Current.connectivity.lastKnownNetworkState = previousLastKnown
            Current.connectivity.refreshNetworkInformation = previousRefresh
            ServerAlerter.networkRetryInterval = previousInterval
            ServerAlerter.networkRetryTimeout = previousTimeout
        }
        ServerAlerter.networkRetryInterval = 0.01
        ServerAlerter.networkRetryTimeout = 0.1
        servers[0].info.connection = ConnectionInfo(
            externalURL: nil,
            internalURL: URL(string: "http://homeassistant.invalid:8123"),
            cloudhookURL: nil,
            remoteUIURL: nil,
            webhookID: "webhook-id",
            webhookSecret: nil,
            internalSSIDs: ["Home"],
            internalHardwareAddresses: nil,
            isLocalPushEnabled: false,
            securityExceptions: .init(),
            connectionAccessSecurityLevel: .mostSecure
        )
        Current.connectivity.lastKnownNetworkState = { NetworkState() }
        var refreshes = 0
        Current.connectivity.refreshNetworkInformation = { refreshes += 1 }
        let alert = ServerAlert(
            id: UUID().uuidString,
            date: Date(timeIntervalSinceNow: -100),
            url: randomURL(),
            message: "msg",
            adminOnly: true,
            ios: .init(min: .init(major: 1), max: nil),
            core: .init(min: nil, max: nil)
        )
        let url = URL(string: "https://alerts.home-assistant.io/mobile.json")!
        Current.settingsStore.privacy.alerts = true
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let feed = try encoder.encode([alert])
        stubDescriptors.append(stub(condition: { $0.url == url }, response: { _ in
            HTTPStubsResponse(data: feed, statusCode: 200, headers: [:])
        }))

        XCTAssertThrowsError(try hang(alerter.check(dueToUserInteraction: false)))
        XCTAssertGreaterThan(refreshes, 1)
    }

    /// Asking the servers whether the user is an administrator can take up to `userTimeout`, so an alert
    /// that is not admin-only shows without asking.
    func testAlertsThatAreNotAdminOnlyDoNotAskTheServers() throws {
        let previousRefresh = Current.connectivity.refreshNetworkInformation
        defer { Current.connectivity.refreshNetworkInformation = previousRefresh }
        var refreshes = 0
        Current.connectivity.refreshNetworkInformation = { refreshes += 1 }
        let alert = ServerAlert(
            id: UUID().uuidString,
            date: Date(timeIntervalSinceNow: -100),
            url: randomURL(),
            message: "msg",
            adminOnly: false,
            ios: .init(min: .init(major: 1), max: nil),
            core: .init(min: nil, max: nil)
        )
        try setUp(response: .success([alert]))

        XCTAssertEqual(try hang(alerter.check(dueToUserInteraction: false)), alert)
        XCTAssertEqual(refreshes, 0)
    }

    /// The servers can take a while to say whether the user is an administrator, and what the alert covers
    /// can be updated meanwhile: it is only shown if it still applies once they have answered.
    func testAnAdminOnlyAlertIsLeftOutWhenItNoLongerAppliesAfterAsking() throws {
        let previousLastKnown = Current.connectivity.lastKnownNetworkState
        let previousRefresh = Current.connectivity.refreshNetworkInformation
        defer {
            Current.connectivity.lastKnownNetworkState = previousLastKnown
            Current.connectivity.refreshNetworkInformation = previousRefresh
        }
        let home = NetworkState(ssid: "Home")
        Current.clientVersion = { Version(major: 100, minor: 0, patch: 0) }
        servers[0].info.connection = ConnectionInfo(
            externalURL: nil,
            internalURL: URL(string: "http://homeassistant.invalid:8123"),
            cloudhookURL: nil,
            remoteUIURL: nil,
            webhookID: "webhook-id",
            webhookSecret: nil,
            internalSSIDs: ["Home"],
            internalHardwareAddresses: nil,
            isLocalPushEnabled: false,
            securityExceptions: .init(),
            connectionAccessSecurityLevel: .mostSecure
        )
        let alert = ServerAlert(
            id: UUID().uuidString,
            date: Date(timeIntervalSinceNow: -100),
            url: randomURL(),
            message: "msg",
            adminOnly: true,
            ios: .init(min: .init(major: 75), max: .init(major: 125)),
            core: .init(min: nil, max: nil)
        )
        Current.connectivity.lastKnownNetworkState = { home }
        try setUp(response: .success([alert]))
        // Other parts of the app refresh the network too, so the update only lands once the feed was read.
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let feed = try encoder.encode([alert])
        let served = OSAllocatedUnfairLock(initialState: false)
        let url = URL(string: "https://alerts.home-assistant.io/mobile.json")!
        stubDescriptors.append(stub(condition: { $0.url == url }, response: { _ in
            served.withLock { $0 = true }
            return HTTPStubsResponse(data: feed, statusCode: 200, headers: [:])
        }))
        // The app is updated past the alert's range while the servers are being asked.
        Current.connectivity.refreshNetworkInformation = {
            if served.withLock({ $0 }) {
                Current.clientVersion = { Version(major: 200, minor: 0, patch: 0) }
            }
        }

        XCTAssertThrowsError(try hang(alerter.check(dueToUserInteraction: false)))
    }

    /// Leaving the Alerts screen cancels the lookup, which stops learning the network rather than
    /// refreshing it without pause until the time runs out.
    func testCancellingTheLookupStopsRefreshingTheNetwork() async throws {
        let previousLastKnown = Current.connectivity.lastKnownNetworkState
        let previousRefresh = Current.connectivity.refreshNetworkInformation
        let previousInterval = ServerAlerter.networkRetryInterval
        let previousTimeout = ServerAlerter.networkRetryTimeout
        defer {
            Current.connectivity.lastKnownNetworkState = previousLastKnown
            Current.connectivity.refreshNetworkInformation = previousRefresh
            ServerAlerter.networkRetryInterval = previousInterval
            ServerAlerter.networkRetryTimeout = previousTimeout
        }
        ServerAlerter.networkRetryInterval = 0.05
        ServerAlerter.networkRetryTimeout = 5
        servers[0].info.connection = ConnectionInfo(
            externalURL: nil,
            internalURL: URL(string: "http://homeassistant.invalid:8123"),
            cloudhookURL: nil,
            remoteUIURL: nil,
            webhookID: "webhook-id",
            webhookSecret: nil,
            internalSSIDs: ["Home"],
            internalHardwareAddresses: nil,
            isLocalPushEnabled: false,
            securityExceptions: .init(),
            connectionAccessSecurityLevel: .mostSecure
        )
        Current.connectivity.lastKnownNetworkState = { NetworkState() }
        let refreshes = OSAllocatedUnfairLock(initialState: 0)
        Current.connectivity.refreshNetworkInformation = { refreshes.withLock { $0 += 1 } }
        let alert = ServerAlert(
            id: UUID().uuidString,
            date: Date(timeIntervalSinceNow: -100),
            url: randomURL(),
            message: "msg",
            adminOnly: true,
            ios: .init(min: nil, max: nil),
            core: .init(min: nil, max: nil)
        )
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let feed = try encoder.encode([alert])
        let url = URL(string: "https://alerts.home-assistant.io/mobile.json")!
        stubDescriptors.append(stub(condition: { $0.url == url }, response: { _ in
            HTTPStubsResponse(data: feed, statusCode: 200, headers: [:])
        }))

        let alerter = try XCTUnwrap(alerter)
        let lookup = Task { try await alerter.allAlerts() }
        try await Task.sleep(for: .seconds(0.2))
        lookup.cancel()
        _ = try? await lookup.value
        let afterCancelling = refreshes.withLock { $0 }
        try await Task.sleep(for: .seconds(0.2))

        XCTAssertEqual(refreshes.withLock { $0 }, afterCancelling)
        XCTAssertLessThan(afterCancelling, 10)
    }

    /// The end-to-end tests hand the app their own feed, which only their configuration honours.
    func testOnlyTheEndToEndConfigurationReadsAFeedOverride() throws {
        let suiteName = "ServerAlerterTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let published = URL(string: "https://alerts.home-assistant.io/mobile.json")

        XCTAssertEqual(ServerAlerter.feedURL(defaults: defaults, configuration: .fastlaneSnapshot), published)

        defaults.set("data:application/json;base64,W10=", forKey: ServerAlerter.e2eFeedURLKey)
        XCTAssertEqual(
            ServerAlerter.feedURL(defaults: defaults, configuration: .fastlaneSnapshot).absoluteString,
            "data:application/json;base64,W10="
        )
        XCTAssertEqual(ServerAlerter.feedURL(defaults: defaults, configuration: .debug), published)
        XCTAssertEqual(ServerAlerter.feedURL(defaults: defaults, configuration: .release), published)
    }

    func testOnlyAlertNotificationsCarryAnAlertURL() {
        let content = UNMutableNotificationContent()
        XCTAssertNil(ServerAlerter.notificationURL(from: content))
        content.userInfo = ["url": "https://example.com"]
        XCTAssertNil(ServerAlerter.notificationURL(from: content))
    }

    func testAllAlertsListsEveryAlertNewestFirstForAnAdmin() async throws {
        let older = ServerAlert(
            id: UUID().uuidString,
            date: Date(timeIntervalSinceNow: -1000),
            url: randomURL(),
            message: "older",
            adminOnly: true,
            ios: .init(min: nil, max: nil),
            core: .init(min: nil, max: nil)
        )
        let newer = ServerAlert(
            id: UUID().uuidString,
            date: Date(timeIntervalSinceNow: -100),
            url: randomURL(),
            message: "newer",
            adminOnly: false,
            ios: .init(min: .init(major: 200), max: nil),
            core: .init(min: nil, max: nil)
        )

        try setUp(userIsAdmin: true, response: .success([older, newer]))
        let alerts = try await alerter.allAlerts()
        XCTAssertEqual(alerts, [newer, older])
    }

    /// Someone who administers none of their servers is not shown admin-only alerts.
    func testAllAlertsLeavesAdminOnlyAlertsOutForOtherUsers() async throws {
        Current.clientVersion = { Version(major: 100, minor: 0, patch: 0) }

        let older = ServerAlert(
            id: UUID().uuidString,
            date: Date(timeIntervalSinceNow: -1000),
            url: randomURL(),
            message: "older",
            adminOnly: true,
            ios: .init(min: nil, max: nil),
            core: .init(min: nil, max: nil)
        )
        let newer = ServerAlert(
            id: UUID().uuidString,
            date: Date(timeIntervalSinceNow: -100),
            url: randomURL(),
            message: "newer",
            adminOnly: false,
            ios: .init(min: .init(major: 200), max: nil),
            core: .init(min: nil, max: nil)
        )

        try setUp(userIsAdmin: false, response: .success([older, newer]))
        let alerts = try await alerter.allAlerts()
        XCTAssertEqual(alerts, [newer])
    }
}
