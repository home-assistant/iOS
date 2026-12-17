/// What a vacuum can do, as the bits of its `supported_features`: the frontend's
/// `VacuumEntityFeature`.
public enum VacuumFeature: Int, CaseIterable {
    case turnOn = 1
    case turnOff = 2
    case pause = 4
    case stop = 8
    case returnHome = 16
    case fanSpeed = 32
    case status = 128
    case sendCommand = 256
    case locate = 512
    case cleanSpot = 1024
    case map = 2048
    case state = 4096
    case start = 8192
    case cleanArea = 16384

    /// Whether a vacuum whose `supported_features` is `features` can do this.
    public func isSupported(by features: Int) -> Bool {
        features & rawValue != 0
    }
}
