#if !os(watchOS)
import SwiftUI

/// One device of an ``HAEnergyDevicesChart``: its name (with " (untracked)" already added for a
/// parent), its total for the period and the compared period's, and its colour from the graph
/// palette.
public struct HAEnergyDevicesChartItem: Identifiable {
    public let id: String
    public let name: String
    public let value: Double
    /// `value` with its unit, for the pie's legend: "0.18 kWh".
    public let valueText: String
    public let compareValue: Double?
    /// The palette colour; bars and slices fill with half of it and are outlined with all of it.
    public let color: Color
    /// Whether a tap on the name opens the device, false for "Untracked consumption".
    public let isTappable: Bool

    public init(
        id: String,
        name: String,
        value: Double,
        valueText: String,
        compareValue: Double? = nil,
        color: Color,
        isTappable: Bool = true
    ) {
        self.id = id
        self.name = name
        self.value = value
        self.valueText = valueText
        self.compareValue = compareValue
        self.color = color
        self.isTappable = isTappable
    }
}

extension HAEnergyDevicesChartItem: FrontendComponent {
    public static var frontendComponentName: String { "hui-energy-devices-graph-card" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
