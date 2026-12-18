#if !os(watchOS)
import SwiftUI

/// One entry of an ``HAEnergyChartLegend``: a series, its colour and, optionally, a figure such as
/// its total for the period ("0.18 kWh").
public struct HAEnergyChartLegendItem: Identifiable {
    public let id: String
    public let name: String
    /// The check mark's colour: the series' fill, as the frontend takes the dataset's `color`.
    public let color: Color
    public let value: String?
    /// Whether a tap on the name is answered (the frontend's `click-label-for-more-info`, off for
    /// "Untracked consumption").
    public let isLabelTappable: Bool

    public init(id: String, name: String, color: Color, value: String? = nil, isLabelTappable: Bool = true) {
        self.id = id
        self.name = name
        self.color = color
        self.value = value
        self.isLabelTappable = isLabelTappable
    }
}

extension HAEnergyChartLegendItem: FrontendComponent {
    public static var frontendComponentName: String { "ha-chart-base" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
