import Foundation
@testable import Shared
import SharedTesting
import Testing

/// The frontmost application is a Mac-only reading: elsewhere the signaler never observes anything.
@Suite(.isolatedEnvironment)
struct FrontmostAppSensorTests {
    #if !targetEnvironment(macCatalyst)
    @Test func theSignalerNeverObservesOffTheMac() {
        let signaler = FrontmostAppSensorUpdateSignaler(signal: {})

        signaler.observe()
        #expect(signaler.isObserving == false)

        signaler.stopObserving()
        #expect(signaler.isObserving == false)
    }
    #endif
}
