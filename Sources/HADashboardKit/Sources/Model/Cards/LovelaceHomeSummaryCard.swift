import Foundation

/// One of the home dashboard's summaries ("2 lights on"): the frontend's `HomeSummaryCard`.
public struct LovelaceHomeSummaryCard: Equatable, Sendable {
    public let summary: HomeSummary
    public let alertEntities: [SecurityAlertEntity]
    public let hiddenEntities: [String]
    public let isVertical: Bool
    public let tapAction: LovelaceAction?

    public init(value: LovelaceValue) {
        self.summary = HomeSummary(rawValue: value["summary"]?.stringValue ?? "") ?? .unknown
        self.alertEntities = SecurityAlertEntity.list(from: value["alert_entities"])
        self.hiddenEntities = value["hidden_entities"]?.stringArrayValue ?? []
        self.isVertical = value["vertical"]?.boolValue ?? false
        self.tapAction = LovelaceAction(value: value["tap_action"])
    }
}
