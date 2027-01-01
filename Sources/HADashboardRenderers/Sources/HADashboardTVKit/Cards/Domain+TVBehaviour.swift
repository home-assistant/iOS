#if os(tvOS)
extension Domain {
    /// Whether selecting an entity of this kind acts on it at once: the ones whose icon acts on a tile
    /// in the browser. Locks, covers and alarms are not among them, and open their details.
    var actsWhenSelected: Bool {
        togglesOnTap || tileIconPresses
    }
}
#endif
