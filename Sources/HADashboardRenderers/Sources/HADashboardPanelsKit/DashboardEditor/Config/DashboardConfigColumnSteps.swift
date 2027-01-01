import HADashboardRuntimeKit

/// The widths a card can be set to: every third column, or each of them for one that is, or can only
/// be, in between.
struct DashboardConfigColumnSteps: Equatable {
    let isPrecise: Bool
    let step: Int
    let limits: ClosedRange<Int>
    /// Whether there is a coarse choice to go back to.
    let canRound: Bool

    init(draft: DashboardCardLayoutDraft, isPrecise: Bool) {
        let step = DashboardCardLayoutDraft.columnStep
        let limits = draft.columnLimits
        let lower = (limits.lowerBound + step - 1) / step * step
        let upper = limits.upperBound / step * step
        self.canRound = lower <= upper
        self.isPrecise = isPrecise || draft.needsPreciseColumns || lower > upper
        self.step = self.isPrecise ? 1 : step
        self.limits = self.isPrecise ? limits : lower ... max(lower, upper)
    }
}
