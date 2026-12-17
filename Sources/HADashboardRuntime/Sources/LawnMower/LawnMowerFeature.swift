/// What a lawn mower can do, as the bits of its `supported_features`: the frontend's
/// `LawnMowerEntityFeature`.
public enum LawnMowerFeature: Int, CaseIterable {
    case startMowing = 1
    case pause = 2
    case dock = 4
    case stop = 8

    /// Whether a mower whose `supported_features` is `features` can do this.
    public func isSupported(by features: Int) -> Bool {
        features & rawValue != 0
    }
}
