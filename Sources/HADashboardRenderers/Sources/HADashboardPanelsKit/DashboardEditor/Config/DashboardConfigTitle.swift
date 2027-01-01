import HADashboardRuntimeKit
import HADashboardUIKit

/// What the page that edits a card, a badge or a section is called.
@MainActor
enum DashboardConfigTitle {
    static func card(_ value: HADashboardValue, words: DashboardFrontendWords) -> String {
        guard let type = value["type"]?.stringValue, !type.isEmpty else {
            return words.text("edit_card.header")
        }
        return words.text(
            "edit_card.typed_header",
            ["type": DashboardCardCatalog.name(ofType: type, words: words)]
        )
    }

    /// An automatic section is called by its strategy.
    static func section(_ value: HADashboardValue, words: DashboardFrontendWords) -> String {
        guard let type = value["strategy"]?["type"]?.stringValue,
              let name = words.optional("section_strategy.\(type).name") else {
            return words.text("edit_section.header")
        }
        return words.text("edit_section.typed_header", ["type": name])
    }

    static func badge(_ value: HADashboardValue, words: DashboardFrontendWords) -> String {
        let type = value["type"]?.stringValue ?? "entity"
        guard !type.isEmpty else {
            return words.text("edit_badge.header")
        }
        return words.text(
            "edit_badge.typed_header",
            ["type": DashboardBadgeCatalog.name(ofType: type, words: words)]
        )
    }
}
