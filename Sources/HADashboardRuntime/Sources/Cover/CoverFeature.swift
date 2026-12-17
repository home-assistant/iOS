/// What a cover can do, as the bits of its `supported_features`: the frontend's
/// `CoverEntityFeature`.
public enum CoverFeature: Int, CaseIterable {
    case open = 1
    case close = 2
    case setPosition = 4
    case stop = 8
    case openTilt = 16
    case closeTilt = 32
    case stopTilt = 64
    case setTiltPosition = 128

    /// Whether a cover whose `supported_features` is `features` can do this.
    public func isSupported(by features: Int) -> Bool {
        features & rawValue != 0
    }
}
