import Foundation

/// A bar or a slice of the "Individual devices" chart.
public struct EnergyDeviceTotal: Equatable, Sendable {
    /// The device's meter; `nil` for the untracked slice.
    public let statistic: String?
    public let label: EnergyLabel
    /// The device's place among the devices as they are set up, which picks its colour from the
    /// graph palette; `nil` for the untracked slice (`--history-unknown-color`).
    public let paletteIndex: Int?
    /// What it used over the stretch, in kWh, and over the compared one (`nil` without).
    public let value: Double
    public let compareValue: Double?

    public init(statistic: String?, label: EnergyLabel, paletteIndex: Int?, value: Double, compareValue: Double?) {
        self.statistic = statistic
        self.label = label
        self.paletteIndex = paletteIndex
        self.value = value
        self.compareValue = compareValue
    }
}
