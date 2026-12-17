/// The icons of a cover's open and close buttons, which say which way it moves: the frontend's
/// `computeOpenIcon` and `computeCloseIcon` (`common/entity/cover_icon.ts`).
public extension DeviceClass {
    var coverOpenIcon: MaterialDesignIcons {
        switch self {
        case .door: .doorOpenIcon
        case .gate: .gateOpenIcon
        case .curtain: .arrowExpandHorizontalIcon
        // An awning opens by coming down.
        case .awning: .arrowDownIcon
        default: .arrowUpIcon
        }
    }

    var coverCloseIcon: MaterialDesignIcons {
        switch self {
        case .door: .doorClosedIcon
        case .gate: .gateIcon
        case .curtain: .arrowCollapseHorizontalIcon
        case .awning: .arrowUpIcon
        default: .arrowDownIcon
        }
    }

    /// The open button's icon for a cover whose `device_class` attribute is this.
    static func coverOpenIcon(_ deviceClass: Any?) -> MaterialDesignIcons {
        (deviceClass as? String).flatMap(DeviceClass.init(rawValue:))?.coverOpenIcon ?? .arrowUpIcon
    }

    /// The close button's icon for a cover whose `device_class` attribute is this.
    static func coverCloseIcon(_ deviceClass: Any?) -> MaterialDesignIcons {
        (deviceClass as? String).flatMap(DeviceClass.init(rawValue:))?.coverCloseIcon ?? .arrowDownIcon
    }
}
