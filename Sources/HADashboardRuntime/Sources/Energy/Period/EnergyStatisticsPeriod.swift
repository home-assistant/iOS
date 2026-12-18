import Foundation

/// The parts `recorder/statistics_during_period` splits a stretch into.
public enum EnergyStatisticsPeriod: String, CaseIterable, Sendable {
    case fiveMinutes = "5minute"
    case hour
    case day
    case month
}
