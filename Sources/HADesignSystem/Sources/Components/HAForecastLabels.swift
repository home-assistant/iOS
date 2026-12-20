#if !os(watchOS)
/// The line of small labels under an ``HAForecastGraph``: the frontend's `graph-labels.ts`.
public enum HAForecastLabels: Equatable, Sendable {
    /// Each label centred in an equal share of the width, as the days are (`renderDayLabels`).
    case even([String])
    /// The first label at the leading edge, the last at the trailing one and the others spread
    /// between, as the hours under a line are (`renderHourLabels`).
    case justified([String])
    /// Labels centred in the slots they name, out of `count` slots, as the hours under the bars of
    /// an hourly graph are (`renderHourSlotLabels`).
    case slots(count: Int, labels: [Int: String])
}
#endif
