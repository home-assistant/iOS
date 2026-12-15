import Foundation
import GRDB
@testable import Shared
import SharedTesting
import Testing
import WatchConnectivity

/// The push half of `WatchMirrorPushCoordinator`, run against a connectivity manager over a fake
/// session: what is transferred to the watch, when it is skipped, and when the watch is asked to
/// re-render its complications. The coordinator's state lives on its own queue, so each push runs
/// there, the way the debounce runs it.
@Suite(.sharedState)
struct WatchMirrorPushCoordinatorTests {
    private final class Handle: WCTransferHandle {}

    private final class FakeSession: WCSessionProtocol {
        var delegateProxy: WCSessionDelegate?
        var activationStateProxy: WCSessionActivationState = .activated
        var isReachableProxy = true
        var hasContentPendingProxy = false
        var applicationContextProxy: [String: Any] = [:]
        var receivedApplicationContextProxy: [String: Any] = [:]
        var outstandingUserInfoTransfersProxy: [[String: Any]] = []
        var isPairedProxy = true
        var isWatchAppInstalledProxy = true
        var isComplicationEnabledProxy = true
        var remainingComplicationUserInfoTransfersProxy = 50
        var watchDirectoryURLProxy: URL?

        private(set) var files: [(handle: Handle, metadata: [String: Any]?)] = []
        private(set) var complicationRequests: [[String: Any]] = []

        func activateProxy() {}
        func sendMessageProxy(
            _ message: [String: Any],
            replyHandler: (([String: Any]) -> Void)?,
            errorHandler: ((Error) -> Void)?
        ) {}
        func updateApplicationContextProxy(_ applicationContext: [String: Any]) throws {}
        func transferUserInfoProxy(_ userInfo: [String: Any]) -> WCTransferHandle { Handle() }

        func transferFileProxy(_ file: URL, metadata: [String: Any]?) -> WCTransferHandle {
            let handle = Handle()
            files.append((handle, metadata))
            return handle
        }

        func transferCurrentComplicationUserInfoProxy(_ userInfo: [String: Any]) -> WCTransferHandle {
            complicationRequests.append(userInfo)
            return Handle()
        }
    }

    private struct Failure: Error {}

    private final class Events: @unchecked Sendable {
        private let lock = NSLock()
        private var texts: [String] = []

        func add(_ event: ClientEvent) {
            lock.lock()
            texts.append(event.text)
            lock.unlock()
        }

        var all: [String] {
            lock.lock()
            defer { lock.unlock() }
            return texts
        }
    }

    private let session = FakeSession()
    private let events = Events()
    private var manager: WatchConnectivityManager { WatchConnectivityManager(session: session) }

    /// Runs `body` against an empty in-memory database and a coordinator whose de-dup caches are clear.
    private func withEmptyDatabase(
        peerVersion: Int = WatchDatabaseMirror.legacyVersion,
        _ body: () throws -> Void
    ) throws {
        let previousVersion = WatchMirrorPushCoordinator.peerMirrorVersion
        WatchMirrorPushCoordinator.peerMirrorVersion = peerVersion
        defer { WatchMirrorPushCoordinator.peerMirrorVersion = previousVersion }
        let database = try DatabaseQueue(path: ":memory:")
        try database.createSchemaWithPrivateDefaults()
        Current.database = { database }
        Current.servers = FakeServerManager(initial: 0)
        Current.clientEventStore = MockClientEventStore(onAddEvent: events.add)
        WatchMirrorPushCoordinator.reset()
        WatchMirrorPushCoordinator.queue.sync {
            WatchMirrorPushCoordinator.pendingComplicationRefresh = false
        }
        defer { WatchMirrorPushCoordinator.reset() }
        try body()
    }

    private func push(
        _ reason: WatchMirrorPushCoordinator.Reason,
        refreshingComplications: Bool = false,
        using manager: WatchConnectivityManager
    ) {
        WatchMirrorPushCoordinator.queue.sync {
            if refreshingComplications {
                WatchMirrorPushCoordinator.pendingComplicationRefresh = true
            }
            WatchMirrorPushCoordinator.performPush(reason: reason, using: manager)
        }
    }

    private var pendingRefresh: Bool {
        WatchMirrorPushCoordinator.queue.sync { WatchMirrorPushCoordinator.pendingComplicationRefresh }
    }

    @Test func aPushTransfersTheMirrorThenAsksTheWatchToRerender() throws {
        try withEmptyDatabase {
            let manager = manager
            push(.complicationSaved, refreshingComplications: true, using: manager)

            let file = try #require(session.files.first)
            #expect(session.files.count == 1)
            let digests = try #require(file.metadata?[WatchDatabaseMirror.digestsKey] as? [String: String])
            #expect(digests.isEmpty == false)
            #expect(file.metadata?[WatchDatabaseMirror.compressedKey] == nil)
            #expect(events.all.count == 1)
            #expect(events.all.first?.hasSuffix("complication saved") == true)
            // Nothing is asked of the watch until the rows have landed.
            #expect(session.complicationRequests.isEmpty)

            manager.resolveFileTransfer(file.handle, error: nil)

            #expect(session.complicationRequests.count == 1)
            #expect(pendingRefresh == false)
        }
    }

    @Test func anUnchangedMirrorIsNotTransferredAgain() throws {
        try withEmptyDatabase {
            let manager = manager
            push(.databaseUpdated, using: manager)
            let file = try #require(session.files.first)
            manager.resolveFileTransfer(file.handle, error: nil)

            push(.complicationSaved, refreshingComplications: true, using: manager)

            #expect(session.files.count == 1)
            // The watch already holds every table, so it is asked to re-render straight away.
            #expect(session.complicationRequests.count == 1)
            #expect(events.all.count == 1)
        }
    }

    @Test func aFailedTransferRearmsTheRefreshAndPushesInFullNextTime() throws {
        try withEmptyDatabase {
            let manager = manager
            push(.complicationSaved, refreshingComplications: true, using: manager)
            let file = try #require(session.files.first)

            manager.resolveFileTransfer(file.handle, error: Failure())

            #expect(pendingRefresh == true)
            #expect(session.complicationRequests.isEmpty)

            // The caches were dropped, so the same data travels again.
            push(.databaseUpdated, using: manager)
            #expect(session.files.count == 2)
        }
    }

    @Test func aPushToAFullReferenceWatchIsCompressed() throws {
        try withEmptyDatabase(peerVersion: WatchDatabaseMirror.fullReferenceVersion) {
            push(.serversChanged, using: manager)

            let file = try #require(session.files.first)
            #expect(file.metadata?[WatchDatabaseMirror.compressedKey] as? Bool == true)
        }
    }

    @Test func nothingIsPushedWithoutAnInstalledWatchApp() throws {
        try withEmptyDatabase {
            session.isWatchAppInstalledProxy = false
            push(.complicationSaved, refreshingComplications: true, using: manager)

            #expect(session.files.isEmpty)
            #expect(session.complicationRequests.isEmpty)
            // The ask is consumed by the push that was skipped.
            #expect(pendingRefresh == false)
        }
    }

    @Test func aMirrorThatCannotBeReadKeepsTheRefreshForTheNextPush() throws {
        try withEmptyDatabase {
            // No tables at all: the snapshot read throws.
            let empty = try DatabaseQueue(path: ":memory:")
            Current.database = { empty }

            push(.complicationSaved, refreshingComplications: true, using: manager)

            #expect(session.files.isEmpty)
            #expect(pendingRefresh == true)
            #expect(events.all.first?.hasPrefix("Watch mirror push failed to build") == true)
        }
    }

    @Test func aRefreshRequestWithoutAnActivatedSessionIsDropped() {
        session.activationStateProxy = .notActivated
        WatchComplicationRefreshRequest.send(using: manager)
        #expect(session.complicationRequests.isEmpty)

        session.activationStateProxy = .activated
        let manager = manager
        WatchComplicationRefreshRequest.send(using: manager)
        #expect(session.complicationRequests.count == 1)
    }
}
