import SwiftUI

/// How ``DashboardHistoryCharts`` draws what it was given, where a card's configuration differs
/// from the history page: the frontend's `state-history-charts` properties a `history-graph` card
/// sets (`names`, `colors`, `showNames`, `insideLabels`, `minYAxis`, `maxYAxis`, `fitYData`,
/// `logarithmicScale`) and its `split_device_classes`.
///
/// The defaults are the history page's.
public struct DashboardHistoryChartOptions {
    /// Names in place of the entities' own, by entity.
    public var names: [String: String]
    /// Colours in place of the charts' palette, by entity.
    public var colors: [String: Color]
    /// Whether the timeline names its rows and the line charts have a legend.
    public var showsNames: Bool
    /// Whether the timeline writes each row's name before its band (a card's `label_position:
    /// side`) rather than under it.
    public var namesBesideTimeline: Bool
    public var minimumValue: Double?
    public var maximumValue: Double?
    public var fitsValues: Bool
    public var isLogarithmic: Bool
    /// Whether entities in one unit but of different device classes get line charts of their own.
    public var splitsDeviceClasses: Bool
    /// About how many round times the time axes mark: fewer on a card than across a page.
    public var approximateTickCount: Int

    public init(
        names: [String: String] = [:],
        colors: [String: Color] = [:],
        showsNames: Bool = true,
        namesBesideTimeline: Bool = false,
        minimumValue: Double? = nil,
        maximumValue: Double? = nil,
        fitsValues: Bool = false,
        isLogarithmic: Bool = false,
        splitsDeviceClasses: Bool = true,
        approximateTickCount: Int = 5
    ) {
        self.approximateTickCount = approximateTickCount
        self.names = names
        self.colors = colors
        self.showsNames = showsNames
        self.namesBesideTimeline = namesBesideTimeline
        self.minimumValue = minimumValue
        self.maximumValue = maximumValue
        self.fitsValues = fitsValues
        self.isLogarithmic = isLogarithmic
        self.splitsDeviceClasses = splitsDeviceClasses
    }
}
