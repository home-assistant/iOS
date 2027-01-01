import HADashboardPanelsKit

/// A page of the dialog that adds a Z-Wave device: the stages that follow one another in place, as a
/// search's do, are one page.
enum ZWaveJSAddNodePage: Hashable {
    /// The ways to add a device.
    case methods
    /// Its code, typed.
    case code
    /// The search for it.
    case search
    /// The security the search is done with.
    case strategy
    case pin
    /// The security classes it asks for.
    case classes
    /// What the controller does with a device that was found.
    case progress
    /// The device's name and area.
    case configure
    /// That it was added with less security than it could.
    case insecure
    case failed

    init(_ stage: ZWaveJSAddNodeStage) {
        self = switch stage {
        case .selectMethod, .selectOtherMethod, .qrScan: .methods
        case .qrCodeInput: .code
        case .loading, .searchDevices, .searchSmartStartDevice, .searchS2Device: .search
        case .chooseSecurityStrategy: .strategy
        case .validateDSKEnterPIN: .pin
        case .grantSecurityClasses: .classes
        case .waitingForDevice, .interviewing, .renameDevice: .progress
        case .configureDevice: .configure
        case .addedInsecure: .insecure
        case .failed, .timedOut: .failed
        }
    }
}
