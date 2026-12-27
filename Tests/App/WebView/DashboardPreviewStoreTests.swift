@testable import Shared
import UIKit
import WebKit
import XCTest

final class DashboardPreviewStoreTests: XCTestCase {
    private let id = UUID().uuidString
    private let address = "https://example.invalid/lovelace/home"
    private let portrait = CGSize(width: 390, height: 844)

    override func tearDown() {
        DashboardPreviewStore.clear(serverID: id)
        super.tearDown()
    }

    private func store(
        _ url: String? = nil,
        login: String = "fixture",
        version: String = "1",
        trusted: URL? = nil,
        size: CGSize? = nil,
        insets: UIEdgeInsets = .zero
    ) -> DashboardPreviewStore? {
        guard let url = URL(string: url ?? address) else { return nil }
        return DashboardPreviewStore(
            serverID: id, login: login, version: version, url: url, trustedInternalURL: trusted,
            windowSize: size ?? portrait, safeArea: insets
        )
    }

    private func jpeg(_ size: CGSize? = nil) throws -> Data {
        let bounds = CGRect(origin: .zero, size: size ?? portrait)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let image = UIGraphicsImageRenderer(bounds: bounds, format: format).image { context in
            UIColor.blue.setFill()
            context.fill(bounds)
        }
        return try XCTUnwrap(image.jpegData(compressionQuality: 0.9))
    }

    func testRejectsUntrustedHTTPAndDeepLinks() throws {
        let local = "http://homeassistant.local:8123/lovelace/home"
        let trusted = try XCTUnwrap(URL(string: local))
        XCTAssertNil(store(local))
        XCTAssertNil(store("http://homeassistant.local/lovelace/home", trusted: trusted))
        XCTAssertNil(store("http://other.local:8123/lovelace/home", trusted: trusted))
        XCTAssertNotNil(store(local, trusted: trusted))
        XCTAssertNil(store(login: ""))
        XCTAssertNil(store(size: .zero))
        for suffix in ["?code=private", "#dialog", "/more", "%2f", "//"] {
            XCTAssertNil(store(address + suffix))
        }
        XCTAssertNil(store("https://reader@example.invalid/"))
    }

    func testOnlyTheSameLoginOriginVersionAndViewCanReadTheImage() async throws {
        let source = try XCTUnwrap(store())
        let now = Date()
        try source.save(jpeg(), now: now)
        for url in [address, "https://example.invalid/?external_auth=1", "https://example.invalid?external_auth=1"] {
            let saved = await store(url)?.read(now: now)
            XCTAssertEqual(saved?.savedAt, now)
            XCTAssertEqual(saved?.image.size, portrait)
        }
        for other in [
            store(login: "other"),
            store(version: "2"),
            store("https://other.invalid/"),
            store("https://example.invalid:8123/"),
            store("https://example.invalid/lovelace/other"),
        ] {
            let destination = try XCTUnwrap(other)
            let saved = await destination.read()
            XCTAssertNil(saved)
        }
        let root = try XCTUnwrap(store("https://example.invalid/"))
        try root.save(jpeg(), now: now.addingTimeInterval(1))
        let original = await source.read(now: now)
        XCTAssertEqual(original?.savedAt, now)
    }

    func testAnOlderWindowFinishingLastCannotReplaceOrDeleteANewerPicture() async throws {
        let first = try XCTUnwrap(store())
        let second = try XCTUnwrap(store("https://example.invalid/lovelace/kitchen"))
        let now = Date()
        let older = now.addingTimeInterval(-2)
        try second.save(jpeg(), now: now)
        try first.save(jpeg(), now: older)
        first.save(Data(), now: older)
        let retained = await second.read()
        XCTAssertEqual(retained?.savedAt, now)
    }

    func testFutureAndExpiredPicturesAreDiscarded() async throws {
        let source = try XCTUnwrap(store())
        let now = Date()
        for interval in [-1.0, 86400] {
            try source.save(jpeg(), now: now)
            let valid = await source.read(now: now.addingTimeInterval(86399))
            XCTAssertNotNil(valid)
            let expired = await source.read(now: now.addingTimeInterval(interval))
            XCTAssertNil(expired)
            let discarded = await source.read(now: now)
            XCTAssertNil(discarded)
        }
    }

    func testCorruptOrOversizedUpdatesCannotResurrectAnOldPicture() async throws {
        let source = try XCTUnwrap(store())
        for data in [Data(), Data([1]), Data(repeating: 1, count: 2_500_001)] {
            try source.save(jpeg())
            let original = await source.read()
            XCTAssertNotNil(original)
            source.save(data)
            let invalid = await source.read()
            XCTAssertNil(invalid)
        }
    }

    func testStorageRecoversWhenTheDestinationWasNotAFile() async throws {
        let source = try XCTUnwrap(store())
        let picture = try jpeg()
        // A directory at the slot blocks the atomic replace. No old image should survive.
        try FileManager.default.createDirectory(at: source.file, withIntermediateDirectories: true)
        source.save(picture)
        let failed = await source.read()
        XCTAssertNil(failed)
        XCTAssertFalse(FileManager.default.fileExists(atPath: source.file.path))
        source.save(picture)
        let recovered = await source.read()
        XCTAssertNotNil(recovered)
    }

    func testHTTPReadAndClearDuringPendingSave() async throws {
        let local = "http://homeassistant.local:8123/lovelace/home"
        let url = try XCTUnwrap(URL(string: local))
        let source = try XCTUnwrap(store(local, trusted: url))
        let picture = try jpeg()
        source.save(picture)
        let read = await source.read()
        XCTAssertNotNil(read)
        source.save(picture)
        DashboardPreviewStore.clear(serverID: id)
        // Another window finishes its snapshot after this window has logged out.
        source.save(picture)
        let next = try XCTUnwrap(store(local, trusted: url))
        let cleared = await next.read()
        XCTAssertNil(cleared)
        next.save(picture)
        let saved = await next.read()
        XCTAssertNotNil(saved)
        let stale = await source.read()
        XCTAssertNil(stale)
    }

    @MainActor
    func testAssetCleanupKeepsThePictureButBrowserResetRemovesIt() async throws {
        let source = try XCTUnwrap(store())
        let handler = WebsiteDataStoreHandler { _, completion in completion() }
        try source.save(jpeg())
        handler.cleanCache(dataTypes: [WKWebsiteDataTypeDiskCache])
        let afterAssetPurge = await source.read()
        XCTAssertNotNil(afterAssetPurge)
        handler.cleanCache()
        let afterReset = await store()?.read()
        XCTAssertNil(afterReset)
    }

    func testTwoPortraitWidthsRemainAvailable() async throws {
        let sizes = [
            CGSize(width: 820, height: 1180), CGSize(width: 420, height: 1180),
            CGSize(width: 1180, height: 820), CGSize(width: 410, height: 590),
        ]
        for size in sizes {
            let window = try XCTUnwrap(store(size: size))
            try window.save(jpeg(size))
        }
        for size in sizes {
            let window = try XCTUnwrap(store(size: size))
            let restored = await window.read()
            XCTAssertEqual(restored?.image.size, size)
            XCTAssertEqual(restored?.windowSize, size)
        }
        let fifth = try XCTUnwrap(store())
        try fifth.save(jpeg())
        var retained = 0
        for size in sizes + [portrait] {
            if await store(size: size)?.read() != nil { retained += 1 }
        }
        XCTAssertEqual(retained, 4)
        let newest = await fifth.read()
        XCTAssertNotNil(newest)
    }

    func testAChangeInTheSafeAreaNeedsANewPicture() async throws {
        let right = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 84)
        let left = UIEdgeInsets(top: 0, left: 84, bottom: 0, right: 0)
        let bottom = UIEdgeInsets(top: 0, left: 0, bottom: 34, right: 84)
        let source = try XCTUnwrap(store(insets: right))
        try source.save(jpeg())
        let matching = await source.read()
        let current = try XCTUnwrap(matching)
        XCTAssertTrue(source.contains(current))
        let top = UIEdgeInsets(top: 44, left: 0, bottom: 0, right: 84)
        for insets in [left, top, bottom, .zero] {
            let alternate = try XCTUnwrap(store(insets: insets))
            XCTAssertFalse(alternate.contains(current))
            let picture = await alternate.read()
            XCTAssertNil(picture)
        }
    }
}
