#if os(tvOS)
/// What an energy graph card shows: the graph, what it is called, and what it adds up to.
struct TVEnergyGraphContent {
    let title: String?
    /// What the whole of it comes to, under the graph.
    var summary: String?
    let graph: TVGraph
    /// The number each thing in the legend comes to is on the card; the values at a moment are read when it
    /// is opened.
    var emptyText: String
}
#endif
