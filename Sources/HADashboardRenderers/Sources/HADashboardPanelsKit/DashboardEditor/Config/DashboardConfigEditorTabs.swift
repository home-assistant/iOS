import HADashboardRuntimeKit

/// The tabs an editor has: its form's, and for the dialog's own card its size in the section and what
/// it is shown on (`hui-card-element-editor`).
enum DashboardConfigEditorTabs {
    /// - Parameters:
    ///   - form: the tabs of the form.
    ///   - isInGrid: whether the card has a size of its own, being in a section of a grid.
    ///   - hasVisibility: whether it has a visibility: a conditional card says that itself.
    static func kinds(
        form: [DashboardConfigFormTabKind],
        isInGrid: Bool,
        hasVisibility: Bool
    ) -> [DashboardConfigFormTabKind] {
        var kinds = form.filter { $0 != .extras }
        if isInGrid {
            kinds.append(.layout)
        }
        if form.contains(.extras) {
            // The visibility is in there, under the interactions.
            kinds.append(.extras)
        } else if hasVisibility {
            kinds.append(.visibility)
        }
        return kinds
    }
}
