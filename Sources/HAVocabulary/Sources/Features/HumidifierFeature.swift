/// What a humidifier can do besides turning on and off, as its `supported_features` says: the
/// frontend's `HumidifierEntityFeature`.
public enum HumidifierFeature: Int, CaseIterable, Sendable {
    case modes = 1

    public func isSupported(by features: Int) -> Bool {
        features & rawValue != 0
    }
}
