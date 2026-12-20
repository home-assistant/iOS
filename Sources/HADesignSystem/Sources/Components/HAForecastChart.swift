#if !os(watchOS)
import SwiftUI

/// What an ``HAForecastGraph`` draws above its labels.
public enum HAForecastChart: Equatable {
    /// A bar in each of `slots` slots that has one.
    case bars([HAForecastBar], style: HAForecastBarStyle, slots: Int)
    /// A smoothed line through `points`, each from 0 to 1 across and from 0 at the top to 1 at
    /// the bottom, with the area under it faintly filled down to `baseline`. `colors` paint it
    /// from the top of the graph to the bottom; empty for the graph's colour.
    case line(points: [CGPoint], baseline: Double, colors: [Color])
    /// What stands in for the graph when there is nothing to draw: the frontend's `.info` line.
    case message(String)
}
#endif
