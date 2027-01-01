@testable import HomeAssistant
import SharedTesting
import Testing

/// Which pages a flow has on its stack, and what is drawn of the ones it went back from.
struct StepPathTests {
    private enum Step {
        case first, second, third
    }

    @Test func aNewStepIsPushedAndOneThatIsThereIsGoneBackTo() {
        var path = StepPath(Step.first)
        path.go(to: .second)
        path.go(to: .third)
        #expect(path.steps == [.first, .second, .third])
        path.go(to: .third)
        #expect(path.count == 3)
        path.go(to: .first)
        #expect(path.steps == [.first])
        #expect(path.last == .first)
    }

    @Test func thePageThatSlidesAwayIsStillDrawn() {
        var path = StepPath(Step.first)
        path.go(to: .second)
        path.goBack(to: 1)
        #expect(path.step(at: 0) == .first)
        #expect(path.step(at: 1) == .second)
        // One that never was is the page the flow is on.
        #expect(path.step(at: 5) == .first)
    }

    @Test(arguments: [0, 2, 3])
    func theFirstPageStaysAndNothingIsGoneBackToThatIsNotThere(count: Int) {
        var path = StepPath(Step.first)
        path.go(to: .second)
        path.goBack(to: count)
        #expect(path.steps == [.first, .second])
    }
}
