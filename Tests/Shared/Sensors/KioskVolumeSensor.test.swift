import Foundation
@testable import Shared
import SharedTesting
import Testing

/// `.sharedState`: observing sets up and tears down the process-wide `AVAudioSession`, which the audio
/// tests also use.
@Suite(.sharedState)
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
