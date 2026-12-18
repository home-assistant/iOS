#if !os(watchOS)
import Foundation

/// How ``HAEnergyDevicesChart`` draws the devices: the frontend's `modes` of
/// `hui-energy-devices-graph-card`, persisted by it under `energy-devices-graph-chart-type`.
public enum HAEnergyDevicesChartMode: String, CaseIterable, Sendable {
    /// One horizontal bar per device.
    case bar
    /// A donut, the total in its middle.
    case pie
}

#endif
