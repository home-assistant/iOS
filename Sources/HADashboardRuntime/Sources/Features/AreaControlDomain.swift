/// A kind of entity an `area-controls` feature has a button for, by the name its `controls`
/// option gives it: the frontend's `AREA_CONTROL_DOMAINS`, in their order, with the filter of
/// `AREA_CONTROLS_BUTTONS` each stands for.
public enum AreaControlDomain: String, CaseIterable, Sendable {
    case light
    case fan
    case coverShutter = "cover-shutter"
    case coverBlind = "cover-blind"
    case coverCurtain = "cover-curtain"
    case coverShade = "cover-shade"
    case coverAwning = "cover-awning"
    case coverGarage = "cover-garage"
    case coverGate = "cover-gate"
    case coverDoor = "cover-door"
    case coverWindow = "cover-window"
    case coverDamper = "cover-damper"
    case `switch`

    /// The domain of the entities the button works.
    public var domain: Domain {
        switch self {
        case .light: .light
        case .fan: .fan
        case .switch: .switch
        case .coverShutter, .coverBlind, .coverCurtain, .coverShade, .coverAwning, .coverGarage, .coverGate,
             .coverDoor, .coverWindow, .coverDamper: .cover
        }
    }

    /// The device class the entities must have, for the covers.
    public var deviceClass: DeviceClass? {
        switch self {
        case .light, .fan, .switch: nil
        case .coverShutter: .shutter
        case .coverBlind: .blind
        case .coverCurtain: .curtain
        case .coverShade: .shade
        case .coverAwning: .awning
        case .coverGarage: .garage
        case .coverGate: .gate
        case .coverDoor: .door
        case .coverWindow: .window
        case .coverDamper: .damper
        }
    }
}
