import Foundation
@testable import Shared
import SharedTesting
import Testing
import UIKit

@Suite(.isolatedEnvironment)
struct KioskBrightnessSensorTests {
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

    /// Brightness notifications are only observed on iOS, as in the signaler itself.
    #if os(iOS) && !targetEnvironment(macCatalyst)
    @Test func aBrightnessChangeSignalsWhileObserving() async {
        let signals = Signals()
        // A center of its own: the app's sensors observe brightness changes on the default one, and a
        // signal there updates every API in the process.
        let center = NotificationCenter()
        let signaler = KioskBrightnessSensorUpdateSignaler(signal: signals.signal, notificationCenter: center)

        signaler.observe()
        signaler.observe()
        #expect(signaler.isObserving)

        center.post(name: UIScreen.brightnessDidChangeNotification, object: nil)
        await #expect(waitUntil { signals.value >= 1 })

        signaler.stopObserving()
        signaler.stopObserving()
        #expect(signaler.isObserving == false)
    }
    #endif
}
