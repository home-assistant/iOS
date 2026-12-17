@testable import HADesignSystem
import Testing

/// When a slider is felt while it is dragged.
struct HASliderHapticsTests {
    private let brightness = HASliderScale(min: 0, max: 100, step: 1)
    private let speeds = HASliderScale(min: 0, max: 4, step: 1)

    @Test func aSliderWithFewStepsTicksAtEachOfThem() {
        #expect(HASliderHaptics.haptic(from: 1, to: 2, scale: speeds) == .step)
        #expect(HASliderHaptics.haptic(from: 3, to: 2, scale: speeds) == .step)
    }

    @Test func aFineSliderTicksAtEveryTenthOfItsRange() {
        #expect(HASliderHaptics.haptic(from: 41, to: 42, scale: brightness) == nil)
        #expect(HASliderHaptics.haptic(from: 49, to: 50, scale: brightness) == .step)
        #expect(HASliderHaptics.haptic(from: 50, to: 49, scale: brightness) == .step)
        #expect(HASliderHaptics.haptic(from: 12, to: 37, scale: brightness) == .step)
    }

    @Test func reachingAnEndIsFeltDifferently() {
        #expect(HASliderHaptics.haptic(from: 3, to: 0, scale: brightness) == .limit)
        #expect(HASliderHaptics.haptic(from: 97, to: 100, scale: brightness) == .limit)
        #expect(HASliderHaptics.haptic(from: 3, to: 4, scale: speeds) == .limit)
    }

    @Test func aSliderThatDidNotMoveIsNotFelt() {
        #expect(HASliderHaptics.haptic(from: 40, to: 40, scale: brightness) == nil)
        #expect(HASliderHaptics.haptic(from: 0, to: 0, scale: brightness) == nil)
        #expect(HASliderHaptics.haptic(from: 1, to: 2, scale: HASliderScale(min: 5, max: 5, step: 1)) == nil)
    }

    @Test func theKindsOfTouchAreNamed() {
        #expect(HAHaptic.allCases.map(\.rawValue) == [
            "tap",
            "toggle",
            "step",
            "limit",
            "success",
            "failure",
            "warning",
        ])
    }
}
