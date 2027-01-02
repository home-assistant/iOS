/// Cards that are drawn together: a section's, or one of the columns of a sidebar view.
struct DashboardCardCollection: Hashable, Sendable {
    /// The list of the configuration the cards are in, from their view on.
    let list: DashboardConfigPath
    /// Which column it is, for a view that draws one list in several.
    var column = 0
}
