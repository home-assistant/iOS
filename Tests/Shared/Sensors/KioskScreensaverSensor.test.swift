import Foundation
import GRDB
@testable import Shared
import SharedTesting
import Testing

@Suite(.isolatedEnvironment)
struct KioskScreensaverSensorTests {
    private final class Signals: @unchecked Sendable {
        private let lock = NSLock()
        private var count = 0

        func signal() {
            lock.lock()
            count += 1
            lock.unlock()
        }

        var value: Int {
            lock.lock()
            defer { lock.unlock() }
            return count
        }
    }

    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(30)
        while !condition() {
            guard Date() < deadline else { return false }
            try? await Task.sleep(for: .milliseconds(20))
        }
        return true
    }

    @Test func showingTheScreensaverSignalsWhileObserving() async throws {
        let database = try DatabaseQueue()
        try database.createSchemaWithPrivateDefaults()
        Current.database = { database }
        let kiosk = KioskModeManager()
        Current.kiosk = kiosk

        let signals = Signals()
        let signaler = KioskScreensaverSensorUpdateSignaler(signal: signals.signal)
        signaler.observe()
        signaler.observe()
        #expect(signaler.isObserving)

        kiosk.setScreensaverVisible(true)
        await #expect(waitUntil { signals.value == 1 })

        signaler.stopObserving()
        signaler.stopObserving()
        #expect(signaler.isObserving == false)

        kiosk.setScreensaverVisible(false)
        #expect(signals.value == 1)
    }
}
