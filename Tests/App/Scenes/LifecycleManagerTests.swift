import Foundation
import GRDB
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// What a launch starts, without a server to connect to.
@MainActor
@Suite(.sharedState)
struct LifecycleManagerTests {
    private final class Counter: @unchecked Sendable {
        private let lock = NSLock()
        private var value = 0
        var count: Int { lock.withLock { value } }
        func increment() { lock.withLock { value += 1 } }
    }

    @Test(arguments: [true, false])
    func aLaunchReadsTheNetworkBeforeItConnects(isMac: Bool) async throws {
        let database = try DatabaseQueue()
        for table in DatabaseQueue.tables() {
            try table.createIfNeeded(database: database)
        }
        Current.database = { database }
        Current.servers = FakeServerManager()
        Current.isMac = isMac
        let networkReads = Counter()
        let previousRefresh = Current.connectivity.refreshNetworkInformation
        Current.connectivity.refreshNetworkInformation = { networkReads.increment() }
        defer { Current.connectivity.refreshNetworkInformation = previousRefresh }

        let manager = LifecycleManager()
        manager.didFinishLaunching()

        let didRead = await LoadTolerantDeadline.waitUntil { networkReads.count > 0 }
        #expect(didRead)
        // Voice tools are off until the user switches them on, on a Mac too.
        #expect(!VoiceToolsServerConfiguration.config.isEnabled)
        withExtendedLifetime(manager) {}
    }
}
