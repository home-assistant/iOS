import Foundation
import GRDB
import HAKit
import HAKit_Mocks
import ObjectMapper
import PromiseKit
@testable import Shared
import SharedTesting
import XCTest

/// The default subscribe and fetch definitions of `LegacyModelManager`: zones come from the entity
/// subscription, notification categories from the mobile app config, both stored in an in-memory
/// database.
class LegacyModelManagerSubscriptionsTests: XCTestCase {
    private final class ConfigAPI: HomeAssistantAPI {
        var config = MobileAppConfig()

        override func GetMobileAppConfig() -> Promise<MobileAppConfig> {
            .value(config)
        }
    }

    private var snapshot: CurrentSnapshot!
    private var database: DatabaseQueue!
    private var testQueue: DispatchQueue!
    private var manager: LegacyModelManager!
    private var api: ConfigAPI!
    private var connection: HAMockConnection!

    override func setUpWithError() throws {
        try super.setUpWithError()
        snapshot = CurrentSnapshot()

        database = try DatabaseQueue()
        try AppZoneTable().createIfNeeded(database: database)
        try NotificationCategoryTable().createIfNeeded(database: database)
        Current.database = { [database] in database! }

        testQueue = DispatchQueue(label: #file)
        manager = LegacyModelManager()
        manager.workQueue = testQueue
    }

    override func tearDown() {
        manager?.unsubscribe()
        manager = nil
        connection?.pendingRequests.removeAll()
        connection?.pendingSubscriptions.removeAll()
        connection = nil
        api = nil
        snapshot.restore()
        snapshot = nil
        database = nil
        super.tearDown()
    }

    private func useAPI(version: Version) {
        let servers = FakeServerManager(initial: 0)
        var info = ServerInfo.fake()
        info.version = version
        let server = servers.add(identifier: "zones", serverInfo: info)
        api = ConfigAPI(server: server)
        connection = HAMockConnection()
        api.connection = connection
        Current.servers = servers
        Current.cachedApis = [server.identifier: api]
    }

    private static func zoneEvent(_ zones: [String: (latitude: Double, longitude: Double)]) -> HAData {
        var additions: [String: Any] = [:]
        for (entityID, location) in zones {
            additions[entityID] = [
                "s": "0",
                "a": [
                    "friendly_name": entityID,
                    "latitude": location.latitude,
                    "longitude": location.longitude,
                    "radius": 100.0,
                    "passive": false,
                ],
                "c": "context",
                "lc": 1_700_000_000.0,
            ]
        }
        // Not a zone, so never stored.
        additions["light.kitchen"] = ["s": "on", "a": [:], "c": "context", "lc": 1_700_000_000.0]
        return .dictionary(["a": additions])
    }

    private func zoneIDs() throws -> [String] {
        try database.read { try AppZone.fetchAll($0) }.map(\.entityId).sorted()
    }

    /// Lets every hop between the cache, the work queue, the main queue and the store run.
    private func drain() {
        for _ in 0 ..< 3 {
            let drained = expectation(description: "drained")
            DispatchQueue.main.async {
                self.testQueue.async {
                    DispatchQueue.main.async { drained.fulfill() }
                }
            }
            wait(for: [drained], timeout: 30)
        }
    }

    private func waitForZones(_ expected: [String]) {
        let stored = expectation(for: NSPredicate { _, _ in
            (try? self.zoneIDs()) == expected
        }, evaluatedWith: nil)
        wait(for: [stored], timeout: 30)
    }

    func testZonesFromTheEntitySubscriptionAreStored() throws {
        useAPI(version: Version(major: 2026, minor: 1, patch: 0))
        manager.subscribe(isAppInForeground: { true })

        let subscription = try XCTUnwrap(connection.pendingSubscriptions.first)
        let include = subscription.request.data["include"] as? [String: Any]
        XCTAssertEqual(include?["domains"] as? [String], ["zone", "person"])

        subscription.handler(subscription.cancellable, Self.zoneEvent([
            "zone.home": (52.37, 4.89),
            "zone.work": (52.09, 5.12),
        ]))
        waitForZones(["zone.home", "zone.work"])

        // A change right after the last one is held back.
        subscription.handler(subscription.cancellable, .dictionary(["r": ["zone.work"]]))
        drain()
        XCTAssertEqual(try zoneIDs(), ["zone.home", "zone.work"])
    }

    func testOlderServersAreSubscribedWithoutAFilter() throws {
        useAPI(version: Version(major: 2021, minor: 1, patch: 0))
        manager.subscribe(isAppInForeground: { true })

        let subscription = try XCTUnwrap(connection.pendingSubscriptions.first)
        XCTAssertNil(subscription.request.data["include"])
    }

    func testZonesAreNotStoredWhileInTheBackground() throws {
        useAPI(version: Version(major: 2026, minor: 1, patch: 0))
        manager.subscribe(isAppInForeground: { false })

        let subscription = try XCTUnwrap(connection.pendingSubscriptions.first)
        subscription.handler(subscription.cancellable, Self.zoneEvent(["zone.home": (52.37, 4.89)]))
        drain()

        XCTAssertEqual(try zoneIDs(), [])
    }

    func testFetchStoresTheServersNotificationCategories() throws {
        useAPI(version: Version(major: 2026, minor: 1, patch: 0))
        api.config = try MobileAppConfig(JSON: [
            "push": [
                "categories": [
                    [
                        "name": "Alarm",
                        "identifier": "alarm",
                        "actions": [["title": "Snooze", "identifier": "SNOOZE"]],
                    ],
                ],
            ],
        ])

        let fetched = expectation(description: "fetched")
        manager.fetch(apis: [api]).done { fetched.fulfill() }.catch { XCTFail("\($0)") }
        wait(for: [fetched], timeout: 30)

        let categories = try database.read { try NotificationCategory.fetchAll($0) }
        XCTAssertEqual(categories.map(\.identifier), ["ALARM"])
        XCTAssertEqual(categories.first?.name, "Alarm")
        XCTAssertEqual(categories.first?.serverIdentifier, api.server.identifier.rawValue)
        XCTAssertEqual(categories.first?.isServerControlled, true)
        XCTAssertEqual(categories.first?.actions.map(\.identifier), ["SNOOZE"])
    }

    func testAFailedStoreRejectsTheFetch() throws {
        useAPI(version: Version(major: 2026, minor: 1, patch: 0))
        let empty = try DatabaseQueue()
        Current.database = { empty }

        let rejected = expectation(description: "rejected")
        manager.fetch(apis: [api]).done { XCTFail("stored without a table") }.catch { _ in rejected.fulfill() }
        wait(for: [rejected], timeout: 30)
    }
}
