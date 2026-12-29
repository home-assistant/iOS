import HADashboardPanelsKit

/// Something an integration has to say about a device, above what the device is (`DeviceAlert`).
struct IntegrationDeviceAlert: Equatable, Identifiable {
    let level: HAAlertType
    let text: String

    var id: String { "\(level.rawValue):\(text)" }

    init(level: HAAlertType, text: String) {
        self.level = level
        self.text = text
    }

    /// A comment of the Z-Wave device database; one of a level this version does not know is
    /// drawn as information.
    init(comment: ZWaveJSNodeComment) {
        let level: HAAlertType = switch comment.level {
        case .warning: .warning
        case .error: .error
        case .info, .unknown: .info
        }
        self.init(level: level, text: comment.text)
    }
}
