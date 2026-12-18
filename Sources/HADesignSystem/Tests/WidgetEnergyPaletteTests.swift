#if os(iOS)
import Foundation
import HADesignSystem
import SwiftUI
import Testing
import WidgetKit

/// The number formatting and arrows of the Energy widget. The figures are compared with the same
/// number formatted by Foundation, so the tests check the rounding and the units the widget picks,
/// whatever the simulator's region.
struct WidgetEnergyPaletteTests {
    private static func oneDecimal(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(1)))
    }

    private static func noDecimals(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0)))
    }

    /// One decimal below 100, none from 100 up, the way the energy dashboard prints its totals.
    @Test func quantitiesKeepOneDecimalBelowAHundred() {
        #expect(WidgetEnergyPalette.quantity(12.34) == Self.oneDecimal(12.3))
        #expect(WidgetEnergyPalette.quantity(99.94) == Self.oneDecimal(99.9))
        #expect(WidgetEnergyPalette.quantity(100.4) == Self.noDecimals(100))
        #expect(WidgetEnergyPalette.energy(1234.6) == Self.noDecimals(1235))
    }

    /// The arrow carries the direction, so the number is always a magnitude.
    @Test func quantitiesAreMagnitudes() {
        #expect(WidgetEnergyPalette.quantity(-3.21) == Self.oneDecimal(3.2))
        #expect(WidgetEnergyPalette.quantity(-250) == Self.noDecimals(250))
    }

    @Test func powerScalesFromWattsToKilowattsToMegawatts() {
        #expect(WidgetEnergyPalette.power(999.4) == (999.formatted(), UnitPower.watts.symbol))
        #expect(WidgetEnergyPalette.power(1000) == (Self.oneDecimal(1), UnitPower.kilowatts.symbol))
        #expect(WidgetEnergyPalette.power(-2340) == (Self.oneDecimal(2.3), UnitPower.kilowatts.symbol))
        #expect(WidgetEnergyPalette.power(1_500_000) == (Self.oneDecimal(1.5), UnitPower.megawatts.symbol))
    }

    @Test func costUsesTheServersCurrencyWhenKnown() {
        #expect(WidgetEnergyPalette.cost(3.5, code: "EUR") == 3.5.formatted(.currency(code: "EUR")))
        #expect(WidgetEnergyPalette.cost(3.5, code: nil) == 3.5.formatted(.number.precision(.fractionLength(2))))
    }

    /// Generation and export point up, consumption down, and nothing to report has no arrow.
    @Test func aTotalPointsTheWayEnergyFlowed() {
        #expect(WidgetEnergyPalette.direction(ofTotal: 4) == .up)
        #expect(WidgetEnergyPalette.direction(ofTotal: 0) == .up)
        #expect(WidgetEnergyPalette.direction(ofTotal: -4) == .down)
        #expect(WidgetEnergyPalette.direction(ofTotal: nil) == WidgetEnergyDirection.none)
    }

    /// The grid counts what it supplies as positive, so its arrow runs the other way, and breaking
    /// even reads as not drawing anything.
    @Test func theGridsTotalPointsTheOtherWay() {
        #expect(WidgetEnergyPalette.gridDirection(ofTotal: 4) == .down)
        #expect(WidgetEnergyPalette.gridDirection(ofTotal: 0) == .up)
        #expect(WidgetEnergyPalette.gridDirection(ofTotal: -4) == .up)
        #expect(WidgetEnergyPalette.gridDirection(ofTotal: nil) == WidgetEnergyDirection.none)
    }

    /// On the lock screen the system flattens colour to luminance, so a series colour is only kept
    /// where the widget draws in full colour.
    @Test func seriesColoursOnlyShowInFullColour() {
        let solar = WidgetEnergyPalette.solar
        #expect(WidgetEnergyPalette.accessoryColor(solar, mode: .fullColor) == solar)
        #expect(WidgetEnergyPalette.accessoryColor(WidgetEnergyPalette.solar, mode: .vibrant) == .primary)
        #expect(WidgetEnergyPalette.accessoryColor(WidgetEnergyPalette.solar, mode: .accented) == .primary)
    }
}
#endif
