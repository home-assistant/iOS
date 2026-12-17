@testable import HADesignSystem
import Testing

/// The value axis of a chart, against what the frontend's charts draw for the same readings.
struct HAValueAxisTests {
    @Test func aFlatLineSitsInTheMiddleOfItsAxis() {
        let volume = HAValueAxis(values: [42, 42])
        #expect(volume.marks == [20, 30, 40, 50, 60, 70])
        let temperature = HAValueAxis(values: [15.6])
        #expect(temperature.marks == [6, 9, 12, 15, 18, 21, 24])
    }

    @Test func readingsGetRoundBoundsAroundThem() {
        let axis = HAValueAxis(values: [18.2, 19.4, 22.3, 20.1])
        #expect(axis.lowerBound == 18)
        #expect(axis.upperBound == 23)
        #expect(axis.step == 1)
    }

    @Test func nothingAndZeroStillMakeAnAxis() {
        #expect(HAValueAxis(values: []).marks.count == 6)
        #expect(HAValueAxis(values: [0, 0]).upperBound == 1)
    }

    @Test(arguments: [(0.12, 0.1), (0.2, 0.2), (3.12, 3.0), (4.5, 5.0), (8.4, 10.0), (260.0, 300.0)])
    func aRoughStepIsRounded(rough: Double, expected: Double) {
        #expect(abs(HAValueAxis.roundStep(rough) - expected) < 1e-9)
    }
}
