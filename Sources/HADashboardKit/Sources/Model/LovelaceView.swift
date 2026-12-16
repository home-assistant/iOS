import Foundation

/// A view of a dashboard: the frontend's `LovelaceViewConfig`.
public struct LovelaceView: Equatable, Sendable, Identifiable {
    /// The view's `path`, or its index when it has none. What a `navigate` action names.
    public let id: String
    public let type: LovelaceViewType
    public let title: String?
    public let path: String?
    public let icon: String?
    /// A subview is reached from another view and shows a back button instead of the view tabs.
    public let isSubview: Bool
    public let backPath: String?
    /// The most columns of sections a `sections` view lays out side by side.
    public let maxColumns: Int
    public let sections: [LovelaceSection]
    public let cards: [LovelaceCard]
    public let badges: [LovelaceBadge]
    public let header: LovelaceViewHeader?
    public let sidebar: LovelaceViewSidebar?
    /// Set when the view's content is generated when it is opened, as every view of the home
    /// dashboard is. Its sections and cards are empty until a strategy resolves it.
    public let strategy: LovelaceStrategyReference?
    /// The whole configuration, for what the typed model does not carry.
    public let raw: LovelaceValue

    /// The frontend's default for `max_columns`.
    public static let defaultMaxColumns = 4

    init(value: LovelaceValue, index: Int) {
        self.raw = value
        self.path = value["path"]?.stringValue
        self.id = path ?? String(index)
        self.type = LovelaceViewType(value: value)
        self.title = value["title"]?.stringValue
        self.icon = value["icon"]?.stringValue
        self.isSubview = value["subview"]?.boolValue ?? false
        self.backPath = value["back_path"]?.stringValue
        self.maxColumns = value["max_columns"]?.intValue ?? Self.defaultMaxColumns
        self.sections = LovelaceSection.list(from: value["sections"])
        self.cards = LovelaceCard.list(from: value["cards"])
        self.badges = (value["badges"]?.arrayValue ?? []).enumerated().map { index, badge in
            LovelaceBadge(value: badge, index: index)
        }
        self.header = value["header"].map(LovelaceViewHeader.init(value:))
        self.sidebar = value["sidebar"].map(LovelaceViewSidebar.init(value:))
        self.strategy = LovelaceStrategyReference(value: value["strategy"])
    }
}
