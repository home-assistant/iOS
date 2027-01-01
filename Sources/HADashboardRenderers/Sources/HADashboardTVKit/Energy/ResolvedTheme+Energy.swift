#if os(tvOS)
import SwiftUI

/// The colours of the energy cards: each kind of source in its own, and the devices on the frontend's chart
/// palette.
extension ResolvedTheme {
    /// - Parameter index: which source of its kind it is. The second and later are in other shades of the
    ///   colour, darker on a light theme and lighter on a dark one.
    func color(_ category: EnergySourcesTableCategory, index: Int = 0) -> Color {
        let name = switch category {
        case .home: "primary-color"
        case .solar: "energy-solar-color"
        case .batteryOut: "energy-battery-out-color"
        case .batteryIn: "energy-battery-in-color"
        case .gridConsumption: "energy-grid-consumption-color"
        case .gridReturn: "energy-grid-return-color"
        case .gas: "energy-gas-color"
        case .water: "energy-water-color"
        }
        // A theme may have a colour for each of them.
        if index > 0, let own = color(of: "\(name)-\(index)") {
            return Color(own)
        }
        return color(of: name).map { Color(shaded($0, index: index)) } ?? .gray
    }

    func color(_ kind: EnergyUsageSeriesKind, index: Int?) -> Color {
        let category: EnergySourcesTableCategory = switch kind {
        case .toBattery: .batteryIn
        case .toGrid: .gridReturn
        case .usedSolar: .solar
        case .fromBattery, .usedBattery: .batteryOut
        case .fromGrid, .usedGrid: .gridConsumption
        case .usedHome: .home
        }
        return color(category, index: index ?? 0)
    }

    /// A device's colour, by its place in the list. `nil` for what is not a device.
    func deviceColor(_ index: Int?) -> Color {
        index.map(graphColor) ?? unknownColor
    }

    func color(_ tint: EnergySankey.Node.Tint) -> Color {
        switch tint {
        case let .category(category): color(category)
        case let .palette(index): graphColor(index)
        case .other: unknownColor
        }
    }

    func color(_ severity: EnergyGaugeSeverity?) -> Color {
        let name = switch severity {
        case .green: "success-color"
        case .yellow: "warning-color"
        case .red: "error-color"
        case .normal, nil: "info-color"
        }
        return color(of: name).map(Color.init) ?? .blue
    }

    private var unknownColor: Color {
        color(of: "history-unknown-color").map(Color.init) ?? .gray
    }

    private func shaded(_ color: ThemeColor, index: Int) -> ThemeColor {
        guard index > 0 else {
            return color
        }
        let share = min(0.18 * Double(index), 0.7)
        let end: Double = isDark ? 255 : 0
        func mixed(_ value: Double) -> Double {
            value + (end - value) * share
        }
        return ThemeColor(red: mixed(color.red), green: mixed(color.green), blue: mixed(color.blue))
    }
}
#endif
