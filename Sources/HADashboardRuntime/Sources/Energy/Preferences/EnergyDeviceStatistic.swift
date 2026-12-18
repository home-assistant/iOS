import Foundation

/// Which of a device's statistics a card reads: its meter (`stat_consumption`), or its live power
/// or flow rate (`stat_rate`), as the Now view's cards do.
public enum EnergyDeviceStatistic: String, CaseIterable, Sendable {
    case consumption = "stat_consumption"
    case rate = "stat_rate"
}
