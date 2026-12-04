import Foundation
import HAKit
import OHHTTPStubs
import OHHTTPStubsSwift
import PromiseKit
@testable import Shared
import SharedTesting
import Testing
import UIKit

/// The profile picture flows that end in a download: the current user and the states come from a
/// connection that answers at once, the picture itself from OHHTTPStubs. Stubs and `Current.diskCache`
/// are process-wide, and the completions hop to the main queue, so the suite runs as shared state.
@Suite(.sharedState)
struct HomeAssistantAPIProfilePictureDownloadTests {
    private static let host = "profile-picture.example.com"
    private static let picturePath = "/api/image/serve/avatar/original"

    private final class MemoryDiskCache: DiskCache {
        private let lock = NSLock()
        private var storage: [String: Data] = [:]
        private var deleted: [String] = []
        let failsWrites: Bool

        init(failsWrites: Bool = false) {
            self.failsWrites = failsWrites
        }

        var storedKeys: [String] {
            lock.lock()
            defer { lock.unlock() }
            return Array(storage.keys)
        }

        var deletedKeys: [String] {
            lock.lock()
            defer { lock.unlock() }
            return deleted
        }

        func value<T: Codable>(for key: String) -> Promise<T> {
            lock.lock()
            defer { lock.unlock() }
            if let value = storage[key] as? T {
                return .value(value)
            }
            return Promise(error: URLError(.fileDoesNotExist))
        }

        func set(_ value: some Codable, for key: String) -> Promise<Void> {
            guard !failsWrites else { return Promise(error: URLError(.cannotWriteToFile)) }
            lock.lock()
            defer { lock.unlock() }
            storage[key] = value as? Data
            return .value(())
        }

        func delete(for key: String) -> Promise<Void> {
            guard !failsWrites else { return Promise(error: URLError(.cannotRemoveFile)) }
            lock.lock()
            defer { lock.unlock() }
            storage[key] = nil
            deleted.append(key)
            return .value(())
        }
    }

    private final class Deliveries: @unchecked Sendable {
        private let lock = NSLock()
        private var values: [Bool] = []

        func record(_ delivered: Bool) {
            lock.lock()
            values.append(delivered)
            lock.unlock()
        }

        /// One entry per completion: whether it carried a picture (or URL).
        var all: [Bool] {
            lock.lock()
            defer { lock.unlock() }
            return values
        }
    }

    private static let userData: [String: Any] = [
        "id": "user-id",
        "name": "Profile Tester",
        "is_owner": false,
        "is_admin": true,
        "credentials": [],
        "mfa_modules": [],
    ]

    private static func states(entityPicture: String?) -> HAData {
        var attributes: [String: Any] = ["user_id": "user-id"]
        attributes["entity_picture"] = entityPicture
        return .array([
            .dictionary([
                "entity_id": "person.tester",
                "state": "home",
                "last_changed": "2026-04-23T10:00:00Z",
                "last_updated": "2026-04-23T10:00:00Z",
                "attributes": attributes,
                "context": ["id": "context-id"],
            ]),
        ])
    }

    private func makeAPI(
        baseURL: URL? = URL(string: "https://\(Self.host)"),
        userFails: Bool = false,
        entityPicture: String? = "/api/image/serve/avatar/original"
    ) -> (HomeAssistantAPI, RespondingHAConnection) {
        let server = Server.fake { info in
            info.connection.set(address: baseURL, for: .external)
        }
        let api = HomeAssistantAPI(server: server)
        let connection = RespondingHAConnection { request in
            switch request.type.command {
            case "auth/current_user":
                return userFails ? .failure(.internal(debugDescription: "no user")) :
                    .success(.dictionary(Self.userData))
            case "states":
                return .success(Self.states(entityPicture: entityPicture))
            default:
                return nil
            }
        }
        api.connection = connection
        return (api, connection)
    }

    private func pngData() -> Data {
        let image = UIGraphicsImageRenderer(size: CGSize(width: 2, height: 2)).image { context in
            UIColor.blue.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 2, height: 2))
        }
        return image.pngData() ?? Data()
    }

    private func withPicture(
        _ response: @escaping @Sendable () -> HTTPStubsResponse,
        _ body: () async throws -> Void
    ) async rethrows {
        let descriptor = stub(condition: isHost(Self.host) && isPath(Self.picturePath)) { _ in response() }
        defer { HTTPStubs.removeStub(descriptor) }
        try await body()
    }

    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(30)
        while !condition() {
            guard Date() < deadline else { return false }
            try? await Task.sleep(for: .milliseconds(10))
        }
        return true
    }

    @Test func downloadsAndCachesThePictureOfTheCurrentUser() async throws {
        let cache = MemoryDiskCache()
        Current.diskCache = cache
        let (api, connection) = makeAPI()
        let png = pngData()
        let deliveries = Deliveries()

        try await withPicture({ HTTPStubsResponse(data: png, statusCode: 200, headers: ["Content-Type": "image/png"])
        }) {
            api.profilePicture { deliveries.record($0 != nil) }
            await #expect(waitUntil { deliveries.all.count == 1 })
            await #expect(waitUntil { cache.storedKeys.contains(api.profilePictureCacheKey) })
        }

        #expect(deliveries.all == [true])
        #expect(connection.sentCommands == ["auth/current_user", "states"])
    }

    @Test func aPictureThatFailsToCacheIsStillDelivered() async throws {
        Current.diskCache = MemoryDiskCache(failsWrites: true)
        let (api, _) = makeAPI()
        let png = pngData()
        let deliveries = Deliveries()

        await withPicture({ HTTPStubsResponse(data: png, statusCode: 200, headers: ["Content-Type": "image/png"]) }) {
            api.profilePicture { deliveries.record($0 != nil) }
            await #expect(waitUntil { deliveries.all.count == 1 })
        }

        #expect(deliveries.all == [true])
    }

    @Test func aResponseThatIsNotAnImageDeliversNil() async throws {
        let cache = MemoryDiskCache()
        Current.diskCache = cache
        let (api, _) = makeAPI()
        let deliveries = Deliveries()

        await withPicture({ HTTPStubsResponse(data: Data("not a picture".utf8), statusCode: 200, headers: nil) }) {
            api.profilePicture { deliveries.record($0 != nil) }
            await #expect(waitUntil { deliveries.all.count == 1 })
        }

        #expect(deliveries.all == [false])
        #expect(cache.storedKeys.contains(api.profilePictureCacheKey) == false)
    }

    @Test func aFailedDownloadDeliversNil() async throws {
        Current.diskCache = MemoryDiskCache()
        let (api, _) = makeAPI()
        let deliveries = Deliveries()

        await withPicture({ HTTPStubsResponse(data: Data(), statusCode: 404, headers: nil) }) {
            api.profilePicture { deliveries.record($0 != nil) }
            await #expect(waitUntil { deliveries.all.count == 1 })
        }

        #expect(deliveries.all == [false])
    }

    @Test func noCurrentUserDeliversNil() async throws {
        Current.diskCache = MemoryDiskCache()
        let (api, connection) = makeAPI(userFails: true)
        let pictures = Deliveries()
        let urls = Deliveries()

        api.profilePicture { pictures.record($0 != nil) }
        api.profilePictureURL { urls.record($0 != nil) }

        await #expect(waitUntil { pictures.all.count == 1 && urls.all.count == 1 })
        #expect(pictures.all == [false])
        #expect(urls.all == [false])
        #expect(connection.sentCommands.contains("states") == false)
    }

    @Test func aMissingPictureThatFailsToUncacheStillDeliversNil() async throws {
        let cache = MemoryDiskCache(failsWrites: true)
        Current.diskCache = cache
        let (api, _) = makeAPI(entityPicture: nil)
        let deliveries = Deliveries()

        api.profilePicture { deliveries.record($0 != nil) }

        await #expect(waitUntil { deliveries.all.count == 1 })
        #expect(deliveries.all == [false])
        #expect(cache.deletedKeys.isEmpty)
    }

    @Test func cancellingStopsTheRequestsInFlight() async throws {
        Current.diskCache = MemoryDiskCache()
        let server = Server.fake { info in
            info.connection.set(address: URL(string: "https://\(Self.host)"), for: .external)
        }
        let api = HomeAssistantAPI(server: server)
        // Never answers, so the current user request is still in flight when cancelled.
        let connection = RespondingHAConnection { _ in nil }
        api.connection = connection

        let cancellable = api.profilePictureURL { _ in Issue.record("a cancelled request must not complete") }
        #expect(connection.sentCommands == ["auth/current_user"])

        cancellable.cancel()
        cancellable.cancel()

        #expect(connection.cancellations == 1)
    }

    @Test func pictureURLsResolveOnlyOnTheServersOwnOrigin() async throws {
        Current.diskCache = MemoryDiskCache()

        func resolve(_ picture: String, base: String) async -> URL?? {
            let (api, _) = makeAPI(baseURL: URL(string: base), entityPicture: picture)
            let box = HAProtected<URL??>(value: nil)
            api.profilePictureURL { url in box.mutate { $0 = .some(url) } }
            guard await waitUntil({ box.read { $0 } != nil }) else { return nil }
            return box.read { $0 }
        }

        // An explicit default port is the same origin as none.
        await #expect(
            resolve("https://\(Self.host):443/a.png", base: "https://\(Self.host)")
                == .some(URL(string: "https://\(Self.host):443/a.png"))
        )
        // Plain HTTP compares on port 80.
        await #expect(
            resolve("/a.png", base: "http://\(Self.host)")
                == .some(URL(string: "http://\(Self.host)/a.png"))
        )
        // A URL without a host is never the server's.
        await #expect(resolve("mailto:someone@example.com", base: "https://\(Self.host)") == .some(nil))
        // Without a URL to reach the server, nothing resolves.
        await #expect(resolve("/a.png", base: "") == .some(nil))
    }
}
