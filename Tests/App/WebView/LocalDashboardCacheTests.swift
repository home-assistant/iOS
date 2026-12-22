import GRDB
@testable import Shared
import XCTest

final class LocalDashboardCacheTests: XCTestCase {
    private let serverID = UUID().uuidString
    private let url = URL(string: "https://example.invalid/?external_auth=1")!
    private let page = Data("<head></head><home-assistant></home-assistant>/frontend_latest/app.js".utf8)

    private func store(
        login: String = "alice",
        version: String = "1",
        address: URL? = nil
    ) throws -> LocalDashboardCache {
        try XCTUnwrap(LocalDashboardCache(serverID: serverID, login: login, version: version, url: address ?? url))
    }

    override func tearDownWithError() throws {
        try store().remove()
        try super.tearDownWithError()
    }

    func testPreviewIsPrivateToLoginVersionAndAddress() throws {
        let cache = try store()
        try cache.savePreview(page)
        XCTAssertEqual(cache.preview()?.0, page)
        XCTAssertNil(try store(login: "bob").preview())
        XCTAssertNil(try store(version: "2").preview())
        XCTAssertNil(try store(address: URL(string: "https://other.invalid/?external_auth=1")).preview())
        cache.remove()
        XCTAssertNil(cache.preview())
    }

    func testCredentialsAndNonDashboardPathsAreRejected() {
        for address in [
            "https://a/?token=abc",
            "https://a/config?external_auth=1",
            "https://a/developer-tools?external_auth=1",
            "https://user:pass@a/?external_auth=1",
        ] {
            XCTAssertNil(LocalDashboardCache(serverID: serverID, login: "a", version: "1", url: URL(string: address)!))
        }
    }

    func testPageHonorsOriginPrivacyAndResponseHeaders() throws {
        let cache = try store()
        for header in [["Set-Cookie": "id=private"], ["Cache-Control": "no-store"]] {
            let response = HTTPURLResponse(
                url: url,
                statusCode: 200,
                httpVersion: nil,
                headerFields: header.merging(["Content-Type": "text/html"]) { a, _ in a }
            )!
            try cache.savePage(page, response: response)
            XCTAssertNil(cache.page())
        }
        let headers = ["Content-Type": "text/html", "Content-Security-Policy": "default-src 'self'"]
        let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: headers)!
        try cache.savePage(page, response: response)
        let (body, stored) = try XCTUnwrap(cache.page())
        XCTAssertEqual(body, page)
        XCTAssertEqual(stored.value(forHTTPHeaderField: "Content-Security-Policy"), "default-src 'self'")
        let local = try store(address: URL(string: "http://host.local/?external_auth=1"))
        try local.savePage(page, response: HTTPURLResponse(
            url: local.url,
            statusCode: 200,
            httpVersion: nil,
            headerFields: headers
        )!)
        XCTAssertNil(local.page())
    }

    func testRememberedPathsAcceptOnlyTheRegisteredDashboard() throws {
        let database = try DatabaseQueue()
        try AppPanelTable().createIfNeeded(database: database)
        let previous = Current.database
        Current.database = { database }
        defer { Current.database = previous }
        let custom = try XCTUnwrap(URL(string: "https://example.invalid/hidden-dashboard/kitchen"))
        let regular = try store(address: URL(string: "https://example.invalid/lovelace/kitchen"))
        try regular.savePreview(page)
        XCTAssertEqual(regular.preview()?.0, page)
        try database.write { db in
            for (path, component) in [("hidden-dashboard", "lovelace"), ("dashboard-other", "custom")] {
                try AppPanel(
                    serverId: serverID, title: path, path: path, component: component, showInSidebar: false
                ).insert(db)
            }
        }
        let cache = try store(address: custom)
        XCTAssertEqual(cache.url, custom)
        XCTAssertNil(LocalDashboardCache(serverID: "other", login: "alice", version: "1", url: custom))
        let other = try XCTUnwrap(URL(string: "https://example.invalid/dashboard-other"))
        XCTAssertNil(LocalDashboardCache(serverID: serverID, login: "alice", version: "1", url: other))
    }

    func testOnlyValidLovelaceConfigurationIsPreloaded() throws {
        let cache = try store()
        let response = HTTPURLResponse(
            url: url,
            statusCode: 200,
            httpVersion: nil,
            headerFields: ["Content-Type": "text/html"]
        )!
        try cache.savePage(page, response: response)
        try cache.saveConfiguration("{}")
        XCTAssertEqual(cache.page()?.0, page)
        try cache.saveConfiguration(#"{"path":"lovelace","config":{"views":[{"title":"</script>private"}]}}"#)
        let html = try String(decoding: XCTUnwrap(cache.page()?.0), as: UTF8.self)
        XCTAssertTrue(html.contains("llConfProm"))
        XCTAssertFalse(html.contains("</script>private"))
    }

    func testHomeHTTPOnlyRestoresThePreview() throws {
        let home = URL(string: "http://192.168.178.100:8123")!
        let start = URL(string: "http://192.168.178.100:8123/lovelace/0?external_auth=1")!
        func cache(atHome: Bool) throws -> LocalDashboardCache {
            try XCTUnwrap(LocalDashboardCache(
                serverID: serverID, login: "alice", version: "1", url: start,
                internalURL: home, isOnHomeNetwork: atHome
            ))
        }

        let trusted = try cache(atHome: true)
        let response = try XCTUnwrap(HTTPURLResponse(
            url: start, statusCode: 200, httpVersion: nil, headerFields: ["Content-Type": "text/html"]
        ))
        try trusted.savePage(page, response: response)
        try trusted.saveConfiguration(#"{"path":"lovelace","config":{"views":[]}}"#)
        try trusted.savePreview(page)
        let restored = try cache(atHome: true)
        XCTAssertFalse(restored.allowsFrontend)
        XCTAssertNil(restored.page())
        XCTAssertEqual(restored.preview()?.0, page)

        // Same address and credentials on another Wi-Fi must not expose or overwrite the saved preview.
        let away = try cache(atHome: false)
        XCTAssertFalse(away.hasPage)
        XCTAssertNil(away.page())
        try away.savePage(page + Data("other".utf8), response: response)
        try away.saveConfiguration(#"{"path":"lovelace","config":{"views":[{}]}}"#)
        XCTAssertNil(away.preview())
        XCTAssertNil(try cache(atHome: true).page())
    }

    func testHomeHTTPRequiresMatchingInternalOrigin() throws {
        let start = URL(string: "http://ha.local/lovelace?external_auth=1")!
        for address in ["http://other.local", "http://ha.local:8123", "https://ha.local", "http://user@ha.local"] {
            let cache = try XCTUnwrap(LocalDashboardCache(
                serverID: serverID, login: "alice", version: "1", url: start,
                internalURL: URL(string: address), isOnHomeNetwork: true
            ))
            XCTAssertFalse(cache.allowsPreview, address)
        }
        let cache = try XCTUnwrap(LocalDashboardCache(
            serverID: serverID, login: "alice", version: "1", url: start,
            internalURL: URL(string: "http://HA.local:80"), isOnHomeNetwork: true
        ))
        XCTAssertTrue(cache.allowsPreview)
        let redirected = try XCTUnwrap(HTTPURLResponse(
            url: url, statusCode: 200, httpVersion: nil, headerFields: ["Content-Type": "text/html"]
        ))
        try cache.savePage(page, response: redirected)
        XCTAssertNil(cache.page())
    }

    func testRootRequestAcceptsURLSessionSlashButRejectsAnotherQuery() throws {
        let start = URL(string: "https://ha.local:8123?external_auth=1")!
        let cache = try XCTUnwrap(LocalDashboardCache(
            serverID: serverID, login: "alice", version: "1", url: start,
            internalURL: URL(string: "https://ha.local:8123"), isOnHomeNetwork: true
        ))
        for query in ["different=1", "external_auth=1"] {
            let response = try XCTUnwrap(HTTPURLResponse(
                url: URL(string: "https://ha.local:8123/?\(query)")!,
                statusCode: 200, httpVersion: nil, headerFields: ["Content-Type": "text/html"]
            ))
            try cache.savePage(page, response: response)
            XCTAssertEqual(cache.hasPage, query == "external_auth=1")
        }
        XCTAssertEqual(cache.page()?.1.url, start)
    }

    private func response(_ fields: [String: String] = [:], status: Int = 200) throws -> HTTPURLResponse {
        try XCTUnwrap(HTTPURLResponse(
            url: url, statusCode: status, httpVersion: nil,
            headerFields: fields.merging(["Content-Type": "text/html"]) { old, _ in old }
        ))
    }

    func testOffNetworkCannotReadOrReplaceHTTPPreview() throws {
        let start = try XCTUnwrap(URL(string: "http://ha.local:8123/?external_auth=1"))
        func registration(home: Bool) throws -> LocalDashboardCache {
            try XCTUnwrap(LocalDashboardCache(
                serverID: serverID, login: "alice", version: "1", url: start,
                internalURL: start, isOnHomeNetwork: home
            ))
        }
        let home = try registration(home: true)
        try home.savePreview(page)
        let away = try registration(home: false)
        XCTAssertNil(away.preview())
        try away.savePreview(Data([3]))
        XCTAssertEqual(home.preview()?.0, page)
    }

    func testLogoutInvalidatesAlreadyScheduledWork() throws {
        let pending = try store()
        let otherLogin = try store(login: "bob")
        try otherLogin.savePreview(page)
        pending.remove()
        try pending.savePage(page, response: response())
        try pending.savePreview(page)
        XCTAssertNil(try store().page())
        XCTAssertNil(try store().preview())
        XCTAssertNil(otherLogin.preview())
        let fresh = try store()
        try fresh.savePreview(page)
        XCTAssertNil(pending.preview())
        XCTAssertEqual(fresh.preview()?.0, page)
    }

    func testResponseRequiringRevalidationIsNeverReplayed() throws {
        for fields in [
            ["Cache-Control": "private, No-Cache"], ["Cache-Control": "max-age=0"],
            ["Cache-Control": "max-age=60", "Age": "61"], ["Vary": "Cookie"],
            ["Vary": "*"], ["Pragma": "no-cache"], ["Expires": "0"],
            ["Cache-Control": "no-store"], ["Set-Cookie": "session=test"],
        ] {
            let cache = try store()
            try cache.savePage(page, response: response())
            try cache.savePage(page, response: response(fields))
            XCTAssertNil(cache.page(), String(describing: fields))
            cache.removePage()
        }
    }

    func testRejectsFailuresAndOversizedContent() throws {
        let cache = try store()
        for status in [204, 301, 302, 401, 403, 404, 500] {
            try cache.savePage(page, response: response(status: status))
            XCTAssertFalse(cache.hasPage)
        }
        try cache.savePage(page + Data(count: 1024 * 1024), response: response())
        XCTAssertFalse(cache.hasPage)
        try cache.savePreview(Data(count: 8 * 1024 * 1024 + 1))
        XCTAssertNil(cache.preview())
    }

    func testServerIsolation() throws {
        let other = try XCTUnwrap(LocalDashboardCache(
            serverID: UUID().uuidString, login: "alice", version: "1", url: url
        ))
        defer { other.remove() }
        try other.savePreview(page)
        let current = try store()
        XCTAssertNil(current.preview())
        current.remove()
        XCTAssertEqual(other.preview()?.0, page)
    }

    func testRejectsUnrelatedAndAmbiguousPaths() {
        for path in [
            "some-plugin",
            "lovelace/../admin",
            "lovelace/%2E%2E/admin",
            "lovelace/%2Fconfig",
            "my-tools",
            "dashboard-test/1/2",
        ] {
            let address = URL(string: "https://example.invalid/" + path + "?external_auth=1")!
            XCTAssertNil(LocalDashboardCache(serverID: serverID, login: "x", version: "1", url: address), path)
        }
    }

    func testExpiredAndFutureEntriesAreIgnored() throws {
        let cache = try store()
        try cache.savePage(page, response: response())
        try cache.savePreview(page)
        let files = try FileManager.default.contentsOfDirectory(at: cache.folder, includingPropertiesForKeys: nil)
        XCTAssertEqual(files.count, 2)
        for offset: TimeInterval in [3600, -86500] {
            for file in files {
                try FileManager.default.setAttributes(
                    [.modificationDate: Date(timeIntervalSinceNow: offset)], ofItemAtPath: file.path
                )
            }
            XCTAssertNil(cache.page())
            XCTAssertNil(cache.preview())
        }
        cache.removeExpiredEntries()
        XCTAssertTrue(try FileManager.default.contentsOfDirectory(atPath: cache.folder.path).isEmpty)
    }

    func testCorruptArchiveIsAMissAndCanBeReplaced() throws {
        let cache = try store()
        try cache.savePage(page, response: response())
        let files = try FileManager.default.contentsOfDirectory(at: cache.folder, includingPropertiesForKeys: nil)
        let file = try XCTUnwrap(files.first)
        try Data([0, 1, 2]).write(to: file)
        XCTAssertNil(cache.page())
        XCTAssertFalse(cache.hasPage)
        try cache.savePage(page, response: response())
        XCTAssertEqual(cache.page()?.0, page)
    }

    func testServerDeletionDuringWrites() throws {
        let old = try store()
        DispatchQueue.concurrentPerform(iterations: 24) { index in
            if index == 12 {
                LocalDashboardCache.remove(serverID: serverID)
            } else {
                do {
                    try old.savePreview(page)
                } catch {
                    XCTFail(String(describing: error))
                }
            }
        }
        XCTAssertNil(try store().preview())
        XCTAssertFalse(FileManager.default.fileExists(atPath: old.folder.path))
    }

    func testShorterServerLifetimeTakesPrecedence() throws {
        let cache = try store()
        try cache.savePage(page, response: response(["Cache-Control": "public, max-age=60", "Age": "30"]))
        XCTAssertTrue(cache.hasPage)
        let files = try FileManager.default.contentsOfDirectory(at: cache.folder, includingPropertiesForKeys: nil)
        let file = try XCTUnwrap(files.first)
        try FileManager.default.setAttributes(
            [.modificationDate: Date(timeIntervalSinceNow: -31)], ofItemAtPath: file.path
        )
        XCTAssertFalse(cache.hasPage)
    }
}
