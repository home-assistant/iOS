import Foundation
@testable import Shared

/// The server's component icons as a test sets them: what the app already has, and what asking
/// the server again answers.
final class NativeHomeIconsStub: EntityComponentIconsProviderProtocol, @unchecked Sendable {
    private let lock = NSLock()
    private var stored: EntityComponentIconsMap?
    private let fetched: EntityComponentIconsMap?
    private var fetchCount = 0

    init(stored: EntityComponentIconsMap? = nil, fetched: EntityComponentIconsMap? = nil) {
        self.stored = stored
        self.fetched = fetched
    }

    /// How many times the server was asked.
    var fetches: Int {
        lock.lock()
        defer { lock.unlock() }
        return fetchCount
    }

    func iconsMap(for serverId: String) -> EntityComponentIconsMap? {
        lock.lock()
        defer { lock.unlock() }
        return stored
    }

    func fetch(for server: Server) async -> EntityComponentIconsMap? {
        lock.lock()
        fetchCount += 1
        lock.unlock()
        return fetched
    }
}
