/// What a fan can do, as the bits of its `supported_features`: the frontend's `FanEntityFeature`.
public enum FanFeature: Int, CaseIterable {
    case setSpeed = 1
    case oscillate = 2
    case direction = 4
    case presetMode = 8
    case turnOff = 16
    case turnOn = 32

    /// Whether a fan whose `supported_features` is `features` can do this.
    public func isSupported(by features: Int) -> Bool {
        features & rawValue != 0
    }
}
