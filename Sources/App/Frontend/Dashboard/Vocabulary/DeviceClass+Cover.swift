import Shared

extension DeviceClass {
    /// Whether a cover of this class opens sideways, so that its arrows point left and right
    /// rather than up and down: the frontend's `computeOpenIcon`.
    var opensSideways: Bool {
        switch self {
        case .awning, .door, .gate, .curtain: return true
        default: return false
        }
    }

    /// Whether a cover whose `device_class` attribute is this opens sideways.
    static func opensSideways(_ deviceClass: Any?) -> Bool {
        (deviceClass as? String).flatMap(DeviceClass.init(rawValue:))?.opensSideways ?? false
    }
}
