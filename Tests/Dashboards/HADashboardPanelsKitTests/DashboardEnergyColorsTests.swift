@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI
import Testing
import UIKit

/// The colours of the energy dashboard's sources, series and devices.
/// On the main actor: a SwiftUI colour is turned into a UIKit one there, and from another thread the
/// conversion waits for it, which the test runner can keep busy.
@MainActor
struct DashboardEnergyColorsTests {
    private static let light = UITraitCollection(userInterfaceStyle: .light)

    /// Hue, saturation, brightness and alpha, in light mode.
    private func components(_ color: Color) -> [CGFloat] {
        var hue: CGFloat = 0, saturation: CGFloat = 0, brightness: CGFloat = 0, alpha: CGFloat = 0
        UIColor(color).resolvedColor(with: Self.light).getHue(
            &hue,
            saturation: &saturation,
            brightness: &brightness,
            alpha: &alpha
        )
        return [hue, saturation, brightness, alpha]
    }

    private func isSame(_ lhs: Color, _ rhs: Color) -> Bool {
        zip(components(lhs), components(rhs)).allSatisfy { abs($0 - $1) < 0.002 }
    }

    @Test func theFirstSourceOfAKindTakesItsFrontendColour() {
        #expect(isSame(DashboardEnergyColors.color(.solar), FrontendColors.energySolarColor.color))
        #expect(isSame(DashboardEnergyColors.color(.gridConsumption), FrontendColors.energyGridConsumptionColor.color))
        #expect(isSame(DashboardEnergyColors.color(.gridReturn), FrontendColors.energyGridReturnColor.color))
        #expect(isSame(DashboardEnergyColors.color(.batteryIn), FrontendColors.energyBatteryInColor.color))
        #expect(isSame(DashboardEnergyColors.color(.batteryOut), FrontendColors.energyBatteryOutColor.color))
        #expect(isSame(DashboardEnergyColors.color(.gas), FrontendColors.energyGasColor.color))
        #expect(isSame(DashboardEnergyColors.color(.water), FrontendColors.energyWaterColor.color))
        #expect(isSame(DashboardEnergyColors.color(.home), .haPrimary))
    }

    @Test func eachFurtherSourceIsDarkerByEighteenPoints() {
        let first = components(DashboardEnergyColors.color(.gas, index: 0))
        let second = components(DashboardEnergyColors.color(.gas, index: 1))
        let third = components(DashboardEnergyColors.color(.gas, index: 2))

        #expect(abs(first[0] - second[0]) < 0.002)
        #expect(abs(first[2] - second[2] - 0.18) < 0.002)
        #expect(abs(first[2] - third[2] - 0.36) < 0.002)
        // Never darker than black.
        #expect(components(DashboardEnergyColors.color(.gas, index: 20))[2] == 0)
    }

    @Test func aSeriesTakesTheColourOfTheSourceItIsAbout() {
        let pairs: [(EnergyUsageSeriesKind, EnergySourcesTableCategory)] = [
            (.toBattery, .batteryIn),
            (.toGrid, .gridReturn),
            (.usedSolar, .solar),
            (.fromBattery, .batteryOut),
            (.usedBattery, .batteryOut),
            (.fromGrid, .gridConsumption),
            (.usedGrid, .gridConsumption),
            (.usedHome, .home),
        ]
        for (kind, category) in pairs {
            #expect(isSame(
                DashboardEnergyColors.color(kind, index: 1),
                DashboardEnergyColors.color(category, index: 1)
            ))
            #expect(isSame(DashboardEnergyColors.color(kind, index: nil), DashboardEnergyColors.color(category)))
        }
    }

    @Test func devicesGoRoundTheChartPalette() {
        #expect(isSame(DashboardEnergyColors.palette(0), FrontendColors(rawValue: "--color-1")?.color ?? .clear))
        #expect(isSame(DashboardEnergyColors.palette(5), FrontendColors(rawValue: "--color-6")?.color ?? .clear))
        #expect(isSame(DashboardEnergyColors.palette(54), DashboardEnergyColors.palette(0)))
        #expect(isSame(DashboardEnergyColors.palette(nil), FrontendColors.historyUnknownColor.color))
    }

    @Test func whatTheHomeUsedIsInTheThemesTextColour() {
        let previous = HAThemeStore.current
        defer { HAThemeStore.current = previous }
        HAThemeStore.current = nil
        #expect(isSame(DashboardEnergyColors.usage, .black))
        HAThemeStore.current = HAThemePalette(
            id: "test",
            light: ["primary-text-color": HAThemeRGBA(red: 255, green: 0, blue: 0)],
            dark: [:],
            lightOwn: ["primary-text-color"]
        )
        #expect(isSame(DashboardEnergyColors.usage, Color(red: 1, green: 0, blue: 0)))
    }

    @Test func aNodeOfAFlowDiagramIsInItsSourcesColourOrItsPlaceOnThePalette() {
        #expect(isSame(DashboardEnergyColors.color(.category(.solar)), DashboardEnergyColors.color(.solar)))
        #expect(isSame(DashboardEnergyColors.color(.palette(1)), DashboardEnergyColors.palette(1)))
        #expect(isSame(DashboardEnergyColors.color(.other), FrontendColors.historyUnknownColor.color))
    }
}
