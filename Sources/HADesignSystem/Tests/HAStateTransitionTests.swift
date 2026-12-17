@testable import HADesignSystem
import SwiftUI
import Testing

/// What stands for a state moves to the next one the same way everywhere, and with nothing
/// moving for someone who asked the system for less motion.
struct HAStateTransitionTests {
    @Test func aChangeOfStateIsASpringOrAShortFade() {
        #expect(HAStateTransition.animation(reducesMotion: false) == .spring(response: 0.32, dampingFraction: 0.78))
        #expect(HAStateTransition.animation(reducesMotion: true) == .easeInOut(duration: 0.15))
    }

    @Test func aGlyphShrinksToHalfOnItsWayOut() {
        #expect(HAStateTransition.glyphScale == 0.5)
    }
}
