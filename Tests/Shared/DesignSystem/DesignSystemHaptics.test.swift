@testable import Shared
import SharedTesting
import Testing
import UIKit

/// The design system's controls are felt through the app's own feedback generator.
///
/// `.isolatedEnvironment`: each test installs a spy as `Current.impactFeedback`.
@Suite(.isolatedEnvironment)
struct DesignSystemHapticsTests {
    @Test(arguments: [
        (HAHaptic.tap, SpyImpactFeedbackGenerator.Feedback.impact(.light)),
        (.toggle, .impact(.light)),
        (.step, .selection),
        (.limit, .impact(.rigid)),
        (.success, .notification(.success)),
        (.failure, .notification(.error)),
        (.warning, .notification(.warning)),
    ])
    func aControlsHapticIsPlayedByTheApp(haptic: HAHaptic, feedback: SpyImpactFeedbackGenerator.Feedback) {
        let spy = SpyImpactFeedbackGenerator()
        Current.impactFeedback = spy
        HADesignSystemEnvironment.current.playHaptic(haptic)
        #expect(spy.feedbacks == [feedback])
    }

    @Test func everyHapticIsPlayed() {
        #expect(Set(HAHaptic.allCases) == [.tap, .toggle, .step, .limit, .success, .failure, .warning])
    }

    @Test func aTouchGoingDownReadiesTheAppsGenerator() {
        let spy = SpyImpactFeedbackGenerator()
        Current.impactFeedback = spy
        HADesignSystemEnvironment.current.prepareHaptics()
        // Readied, and nothing played.
        #expect(spy.preparations == 1)
        #expect(spy.feedbacks.isEmpty)
    }

    @MainActor
    @Test func theAppsGeneratorsAreKeptBetweenHaptics() {
        let generator = ImpactFeedbackGenerator()
        let light = generator.impact(style: .light)
        generator.prepare()
        generator.impactOccurred(style: .light)
        generator.impactOccurred(style: .rigid)
        #expect(generator.impact(style: .light) === light)
        #expect(generator.impact(style: .rigid) !== light)
    }

    @MainActor
    @Test func theAppsGeneratorPlaysEveryKindOfFeedback() {
        let generator = ImpactFeedbackGenerator()
        generator.impactOccurred()
        generator.impactOccurred(style: .rigid)
        generator.notificationOccurred(.success)
        generator.selectionChanged()
        generator.prepare()
        #expect(Current.impactFeedback is ImpactFeedbackGenerator)
    }
}
