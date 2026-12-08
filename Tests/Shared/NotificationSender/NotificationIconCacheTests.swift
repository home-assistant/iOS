@testable import Shared
import XCTest

final class NotificationIconCacheTests: XCTestCase {
    private var cache: NotificationIconCacheImpl!
    private var tempDir: URL!

    override func setUp() {
        super.setUp()
        tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("NotificationIconCacheTests-\(UUID().uuidString)", isDirectory: true)
        try? FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        cache = NotificationIconCacheImpl(directory: tempDir, maxEntries: 3)
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: tempDir)
        super.tearDown()
    }

    func testACacheWhoseDirectoryCannotBeCreatedStoresNothing() throws {
        // A file where the directory should be: neither creating the directory nor writing into it works.
        let blocker = tempDir.appendingPathComponent("blocker")
        try Data([0]).write(to: blocker)
        let blocked = NotificationIconCacheImpl(directory: blocker.appendingPathComponent("icons"), maxEntries: 3)

        blocked.setData(Data([1, 2, 3]), forKey: "abc")

        XCTAssertNil(blocked.data(forKey: "abc"))
    }

    func testMissReturnsNil() {
        XCTAssertNil(cache.data(forKey: "missing"))
    }

    func testWriteThenRead_roundTrips() {
        let payload = Data([0x89, 0x50, 0x4E, 0x47])
        cache.setData(payload, forKey: "abc")
        XCTAssertEqual(cache.data(forKey: "abc"), payload)
    }

    func testEviction_dropsOldestWhenOverLimit() throws {
        cache.setData(Data([1]), forKey: "k1")
        cache.setData(Data([2]), forKey: "k2")
        cache.setData(Data([3]), forKey: "k3")

        let fm = FileManager.default
        let now = Date()
        try fm.setAttributes(
            [.modificationDate: now.addingTimeInterval(-30)],
            ofItemAtPath: tempDir.appendingPathComponent("k1").path
        )
        try fm.setAttributes(
            [.modificationDate: now.addingTimeInterval(-20)],
            ofItemAtPath: tempDir.appendingPathComponent("k2").path
        )
        try fm.setAttributes(
            [.modificationDate: now.addingTimeInterval(-10)],
            ofItemAtPath: tempDir.appendingPathComponent("k3").path
        )

        cache.setData(Data([4]), forKey: "k4")

        XCTAssertNil(cache.data(forKey: "k1"), "k1 should be evicted")
        XCTAssertEqual(cache.data(forKey: "k4"), Data([4]))
    }

    func testKeyHashing_returnsSameKeyForSameURL() throws {
        let key1 = try notificationIconCacheKey(for: XCTUnwrap(URL(string: "https://example.com/a.png")))
        let key2 = try notificationIconCacheKey(for: XCTUnwrap(URL(string: "https://example.com/a.png")))
        XCTAssertEqual(key1, key2)
    }

    func testKeyHashing_returnsDifferentKeysForDifferentURLs() throws {
        let k1 = try notificationIconCacheKey(for: XCTUnwrap(URL(string: "https://example.com/a.png")))
        let k2 = try notificationIconCacheKey(for: XCTUnwrap(URL(string: "https://example.com/b.png")))
        XCTAssertNotEqual(k1, k2)
    }

    func testKeyHashing_withServerID() throws {
        let url = try XCTUnwrap(URL(string: "https://example.com/a.png"))
        let keyWithoutServer = notificationIconCacheKey(for: url)
        let keyWithServer1 = notificationIconCacheKey(for: url, serverID: "server1")
        let keyWithServer2 = notificationIconCacheKey(for: url, serverID: "server2")

        XCTAssertNotEqual(keyWithoutServer, keyWithServer1)
        XCTAssertNotEqual(keyWithServer1, keyWithServer2)
    }
}
