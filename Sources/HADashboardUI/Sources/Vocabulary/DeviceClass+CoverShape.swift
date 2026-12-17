extension DeviceClass {
    /// How a cover of this class is drawn in its details: the frontend's `POSITION_SHAPES`. A
    /// class with no drawing of its own is a plain panel.
    var coverShape: HACoverShape {
        switch self {
        case .awning: .awning
        case .blind: .venetian
        case .curtain: .curtain
        case .garage: .garage
        case .gate: .gate
        case .shade: .roller
        case .shutter: .shutter
        default: .panel
        }
    }

    /// The drawing of a cover whose `device_class` attribute is this, for what is controlled: a
    /// cover's tilt is always slats.
    static func coverShape(_ deviceClass: Any?, mode: HACoverControlMode) -> HACoverShape {
        guard mode == .position else {
            return .slats
        }
        return (deviceClass as? String).flatMap(DeviceClass.init(rawValue:))?.coverShape ?? .panel
    }
}
