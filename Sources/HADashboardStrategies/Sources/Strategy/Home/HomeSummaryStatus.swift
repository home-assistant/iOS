import Foundation
import HADashboardKit

/// What a home summary card has to say, as numbers. Turning them into words is the app's, since
/// the words are localized.
public enum HomeSummaryStatus: Equatable, Sendable {
    /// How many lights are on. Zero reads "All off".
    case lights(on: Int)
    /// The lowest and highest of the areas' temperatures.
    case temperatureRange(min: Double, max: Double)
    case alerts(active: Int)
    /// - Parameter hasLocksOrAlarms: without either there is nothing to call "secure".
    case security(warnings: Int, unlockedLocks: Int, disarmedAlarms: Int, hasLocksOrAlarms: Bool)
    case mediaPlayers(playing: Int)
    case maintenance(lowBatteries: Int, problems: Int, unavailable: Int)
    case persons(home: Int)
    /// Nothing to say: no readings, or a summary whose figure comes from elsewhere (energy).
    case none
}
