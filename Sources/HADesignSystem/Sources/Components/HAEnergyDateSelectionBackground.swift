#if !os(watchOS)
/// What the energy date selection sits on.
public enum HAEnergyDateSelectionBackground: String, CaseIterable {
    /// The frontend's raised card.
    case card
    /// A soft blur of what is under it, as a toolbar floating over the content is drawn on iOS.
    case glass
}
#endif
