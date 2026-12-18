#if !os(watchOS)
/// Where an ``HABottomDrawer`` rests.
public enum HABottomDrawerPosition: CaseIterable, Sendable {
    /// Only its top shows.
    case collapsed
    /// It covers half the page.
    case half
    /// It covers nearly all of it.
    case full
}
#endif
