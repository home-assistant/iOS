#if os(tvOS)
/// A tile that leads somewhere or runs something, and is about no entity.
struct TVShortcut {
    let label: String
    let description: String?
    let icon: String?
    let color: String?
    let tapAction: HADashboardAction?

    init(_ card: HADashboardShortcutCard) {
        self.label = card.label ?? card.description ?? ""
        self.description = card.label == nil ? nil : card.description
        self.icon = card.icon
        self.color = card.color
        self.tapAction = card.tapAction
    }

    /// A `button` card with no entity.
    init(_ card: HADashboardButtonCard, strings: DashboardStrings) {
        if case let .text(text) = card.name {
            self.label = text
        } else {
            self.label = strings.run
        }
        self.description = nil
        self.icon = card.icon
        self.color = card.color
        self.tapAction = card.tapAction
    }
}
#endif
