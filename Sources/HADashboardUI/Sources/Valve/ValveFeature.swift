/// What a valve can do, as the bits of its `supported_features`: the frontend's
/// `ValveEntityFeature`.
enum ValveFeature: Int, CaseIterable {
    case open = 1
    case close = 2
    case setPosition = 4
    case stop = 8

    /// Whether a valve whose `supported_features` is `features` can do this.
    func isSupported(by features: Int) -> Bool {
        features & rawValue != 0
    }
}
