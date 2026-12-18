/// What a light can do besides turning on and off, as its `supported_features` says: the
/// frontend's `LightEntityFeature`. Brightness and colours are told by its colour modes instead.
public enum LightFeature: Int, CaseIterable, Sendable {
    case effect = 4
    case flash = 8
    case transition = 32

    public func isSupported(by features: Int) -> Bool {
        features & rawValue != 0
    }
}
