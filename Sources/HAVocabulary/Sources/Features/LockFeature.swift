/// What a lock can do, as the bits of its `supported_features`: the frontend's
/// `LockEntityFeature`.
public enum LockFeature: Int, CaseIterable {
    /// Opens the door, beyond unlocking it.
    case open = 1

    /// Whether a lock whose `supported_features` is `features` can do this.
    public func isSupported(by features: Int) -> Bool {
        features & rawValue != 0
    }
}
