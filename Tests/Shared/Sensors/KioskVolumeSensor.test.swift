import Foundation
@testable import Shared
import SharedTesting
import Testing

@Suite(.isolatedEnvironment)
struct KioskVolumeSensorTests {
    @Test func observingStartsOnceAndStopsOnce() {
        let signaler = KioskVolumeSensorUpdateSignaler(signal: {})

        signaler.observe()
        signaler.observe()
        #expect(signaler.isObserving)

        signaler.stopObserving()
        #expect(signaler.isObserving == false)
        signaler.stopObserving()
        #expect(signaler.isObserving == false)
    }
}
