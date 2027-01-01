#if os(tvOS)
/// How a card shows that the remote is on it.
enum TVCardFocus {
    /// The whole card turns light, as the system's own do.
    case light
    /// The card keeps its look and gets a border: for one that is a picture, a graph, a map or a
    /// table, whose colours mean something.
    case border
}
#endif
