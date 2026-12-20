#if !os(watchOS)
/// How an ``HAForecastGraph`` draws its bars: the two forecast features' own SVGs.
public enum HAForecastBarStyle: Equatable, Sendable {
    /// A pill from a day's low to its high, at most 8 points wide, as the temperature forecast
    /// draws it.
    case range
    /// A column up from the bottom, rounded at the top and at most 16 points wide, faint, with a
    /// dot for a slot without any: the precipitation forecast by day.
    case amount
    /// The same for every hour, from the very bottom of the graph and with less room between the
    /// columns: the precipitation forecast by hour.
    case hourlyAmount
}
#endif
