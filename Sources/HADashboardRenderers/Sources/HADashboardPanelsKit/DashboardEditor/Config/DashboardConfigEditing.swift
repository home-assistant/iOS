import Combine
import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The card, badge, section or view a dialog edits, shared by the pages the dialog opens for its parts:
/// a row, a feature, a card inside a stack. Each of them writes into the same configuration, so that
/// the preview of every page is the whole card, and nothing is saved before the dialog is.
@MainActor
final class DashboardConfigEditing: ObservableObject {
    @Published var root: HADashboardValue
    /// Whether the YAML of the open page cannot be read, so that there is nothing to save.
    @Published var hasProblem = false
    /// What is wrong with single fields of its form, by their names.
    @Published var errors: [String: String] = [:]
    /// Whether it is a card, a badge, a section or a view.
    let kind: DashboardConfigFormKind
    /// Where the card is, when that is in a section of a grid.
    let grid: DashboardConfigGridPlace?
    /// How many columns the view has at most that a section is in.
    let viewColumns: Int
    /// The whole dashboard: a new card starts with an entity it does not show yet.
    let dashboard: HADashboardValue
    let strings: DashboardEditorStrings
    let clipboard: DashboardClipboard
    let services: DashboardConfigServices
    /// What else changes with what a field of the form was given: the value, and the one before it.
    let adjust: (HADashboardValue, HADashboardValue) -> HADashboardValue

    init(
        root: HADashboardValue,
        kind: DashboardConfigFormKind = .card,
        grid: DashboardConfigGridPlace? = nil,
        viewColumns: Int = HADashboardView.defaultMaxColumns,
        dashboard: HADashboardValue = .null,
        strings: DashboardEditorStrings,
        clipboard: DashboardClipboard,
        services: DashboardConfigServices,
        adjust: @escaping (HADashboardValue, HADashboardValue) -> HADashboardValue = { changed, _ in changed }
    ) {
        self.root = root
        self.kind = kind
        self.grid = grid
        self.viewColumns = viewColumns
        self.dashboard = dashboard
        self.strings = strings
        self.clipboard = clipboard
        self.services = services
        self.adjust = adjust
    }

    /// Where the words of the dialog are: they have the same names in each.
    var wordBase: String {
        switch kind {
        case .badge: "edit_badge"
        case .section: "edit_section"
        case .view: "edit_view"
        case .viewHeader: "edit_view_header"
        case .viewFooter: "edit_view_footer"
        default: "edit_card"
        }
    }

    /// The word for going to the YAML, or back to the visual editor.
    func toggleKey(isYAML: Bool) -> String {
        switch kind {
        case .view, .viewHeader, .viewFooter: "\(wordBase).edit_\(isYAML ? "ui" : "yaml")"
        case .badge: "edit_badge.show_\(isYAML ? "visual" : "code")_editor"
        default: "edit_card.show_\(isYAML ? "visual" : "code")_editor"
        }
    }
}
