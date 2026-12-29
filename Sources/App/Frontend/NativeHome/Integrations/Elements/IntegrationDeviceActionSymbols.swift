import HADashboardPanelsKit
import SFSafeSymbols

extension ZHADeviceAction {
    /// The system's symbol that stands for the frontend's icon.
    var symbol: SFSymbol {
        switch self {
        case .reconfigure: .arrowTriangle2Circlepath
        case .add: .plus
        case .manage: .squareGrid2x2
        case .viewNetwork: .point3ConnectedTrianglepathDotted
        case .remove: .trash
        }
    }
}

extension ZWaveJSDeviceAction {
    /// The system's symbol that stands for the frontend's icon.
    var symbol: SFSymbol {
        switch self {
        case .addNode: .plus
        case .deviceConfig: .gearshape
        case .reinterview: .questionmarkBubble
        case .refreshValues: .arrowClockwise
        case .rebuildRoutes: .crossCase
        case .nodeStatistics: .infoCircle
        case .manageCredentials: .personBadgeKey
        case .updateFirmware: .squareAndArrowUp
        case .hardResetController: .trashSlash
        case .remove, .unprovision: .trash
        }
    }
}

extension MatterDeviceAction {
    /// The system's symbol that stands for the frontend's icon.
    var symbol: SFSymbol {
        switch self {
        case .openCommissioningWindow: .squareAndArrowUp
        case .manageFabrics: .squareStack3dUp
        case .reinterview: .bubbleLeftAndBubbleRight
        case .viewThreadNetwork: .antennaRadiowavesLeftAndRight
        case .manageLock: .lock
        case .ping: .questionmarkBubble
        }
    }
}
