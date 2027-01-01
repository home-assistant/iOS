import HADashboardRuntimeKit

/// A row of the home's tree, and how far in it is.
struct DashboardCardPickerRow: Identifiable, Equatable {
    let node: DashboardEntityTree.Node
    let depth: Int

    var id: String {
        node.id
    }
}
