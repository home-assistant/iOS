import HADashboardUI
import SwiftUI
import UIKit

/// The colours of the energy dashboard: each kind of source in its frontend colour, the second
/// and later sources of a kind in darker shades of it (`getEnergyColor`), and the devices on
/// the frontend's chart palette.
enum DashboardEnergyColors {
    static func color(_ category: EnergySourcesTableCategory, index: Int = 0) -> Color {
        let base: Color = switch category {
        case .home: .haPrimary
        case .solar: FrontendColors.energySolarColor.color
        case .batteryOut: FrontendColors.energyBatteryOutColor.color
        case .batteryIn: FrontendColors.energyBatteryInColor.color
        case .gridConsumption: FrontendColors.energyGridConsumptionColor.color
        case .gridReturn: FrontendColors.energyGridReturnColor.color
        case .gas: FrontendColors.energyGasColor.color
        case .water: FrontendColors.energyWaterColor.color
        }
        return shaded(base, index: index)
    }

    static func color(_ kind: EnergyUsageSeriesKind, index: Int?) -> Color {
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

    /// `--color-N` of the frontend's chart palette, N from 1.
    static func palette(_ index: Int?) -> Color {
        guard let index else {
            return FrontendColors.historyUnknownColor.color
        }
        return FrontendColors(rawValue: "--color-\(index % 54 + 1)")?.color ?? .haPrimary
    }

    /// Darker by 18 points of lightness for each further source, as the frontend shades them.
    private static func shaded(_ color: Color, index: Int) -> Color {
        guard index > 0 else {
            return color
        }
        var hue: CGFloat = 0, saturation: CGFloat = 0, brightness: CGFloat = 0, alpha: CGFloat = 0
        UIColor(color).getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha)
        return Color(
            hue: hue,
            saturation: saturation,
            brightness: max(0, brightness - 0.18 * CGFloat(index)),
            opacity: alpha
        )
    }
}
