import Foundation

/// The narrow column a `sections` view shows beside its sections on a wide screen.
public struct LovelaceViewSidebar: Equatable, Sendable {
    public let sections: [LovelaceSection]
    public let visibility: [LovelaceCondition]
    /// What the view's own sections are called where there is only room for them or the sidebar,
    /// and a control switches between the two.
    public let contentLabel: String?
    /// What the sidebar is called on that control.
    public let sidebarLabel: String?

    init(value: LovelaceValue) {
        self.contentLabel = value["content_label"]?.stringValue
        self.sidebarLabel = value["sidebar_label"]?.stringValue
        self.sections = LovelaceSection.list(from: value["sections"])
        self.visibility = LovelaceCondition.list(from: value["visibility"])
    }
}
