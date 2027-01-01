import Foundation

/// The steps of a flow that are pages on a navigation stack (`PushedSteps`), the one it is on last.
struct StepPath<Step: Equatable>: Equatable {
    private(set) var steps: [Step]
    /// The steps the user went back from, which are drawn until they have slid away.
    private var left: [Step] = []

    init(_ first: Step) {
        self.steps = [first]
    }

    var count: Int { steps.count }

    /// The step the flow is on.
    var last: Step { steps[steps.count - 1] }

    /// The step at a place, or the one that was there until the flow went back.
    func step(at index: Int) -> Step {
        if steps.indices.contains(index) {
            return steps[index]
        }
        return left.indices.contains(index) ? left[index] : last
    }

    /// Goes to a step: back to it when it is among the pages, else on to it.
    mutating func go(to step: Step) {
        if let index = steps.firstIndex(of: step) {
            goBack(to: index + 1)
        } else {
            push(step)
        }
    }

    /// Goes on to a step, even one that is among the pages already.
    mutating func push(_ step: Step) {
        steps.append(step)
    }

    /// Leaves only so many pages.
    mutating func goBack(to count: Int) {
        guard count > 0, count < steps.count else {
            return
        }
        left = steps
        steps.removeLast(steps.count - count)
    }
}
