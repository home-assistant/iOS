import Foundation
import SwiftUI

/// A measurement with its last day behind it.
public struct WatchEntityChart: Equatable {
    public var icon: MaterialDesignIcons?
    public var value: String
    public var unit: String?
    /// The values over the day, oldest first. Empty until the history has been read.
    public var series: [Double]
    /// Whether the values are amounts per hour (energy, water), drawn as bars, and not a line.
    public var isTotal: Bool
    public var low: String?
    public var high: String?
    /// What the series spans: "24 h", or "Today" for amounts.
    public var span: String
    public var color: Color
    public var warning: String?

    public init(
        icon: MaterialDesignIcons? = nil,
        value: String,
        unit: String? = nil,
        series: [Double] = [],
        isTotal: Bool = false,
        low: String? = nil,
        high: String? = nil,
        span: String,
        color: Color,
        warning: String? = nil
    ) {
        self.icon = icon
        self.value = value
        self.unit = unit
        self.series = series
        self.isTotal = isTotal
        self.low = low
        self.high = high
        self.span = span
        self.color = color
        self.warning = warning
    }
}
