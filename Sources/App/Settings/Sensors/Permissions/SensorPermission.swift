import Foundation
import Shared

/// A device permission the app can request, listed in `SensorPermissionsView`.
enum SensorPermission: String, CaseIterable, Identifiable {
    case location
    case notification
    case motion
    case focus
    case camera
    case microphone
    case speech
    case bluetooth
    case localNetwork
    case calendar
    case mediaLibrary

    var id: String { rawValue }

    /// The permission a sensor needs before it can report anything, requested when the user
    /// switches that sensor on. `nil` for the sensors that need none.
    ///
    /// Apple Health is absent on purpose: HealthKit asks per data type, from its own screen.
    static func required(forSensorUniqueID uniqueID: String) -> SensorPermission? {
        requirementsBySensorID[uniqueID]
    }

    private static let requirementsBySensorID: [String: SensorPermission] = {
        var requirements: [String: SensorPermission] = [
            WebhookSensorId.activity.rawValue: .motion,
            WebhookSensorId.pressure.rawValue: .motion,
            WebhookSensorId.focus.rawValue: .focus,
            // The Focus name sensor's "Is focused" attribute stands on it too: without it only a
            // Focus paired with the filter can be seen.
            WebhookSensorId.focusName.rawValue: .focus,
            WebhookSensorId.geocodedLocation.rawValue: .location,
            WebhookSensorId.connectivitySSID.rawValue: .location,
            WebhookSensorId.connectivityBSID.rawValue: .location,
            WebhookSensorId.cameraMotion.rawValue: .camera,
            WebhookSensorId.cameraStream.rawValue: .camera,
            WebhookSensorId.nextCalendarEvent.rawValue: .calendar,
            WebhookSensorId.nowPlaying.rawValue: .mediaLibrary,
        ]
        for uniqueID in PedometerSensor.allSensorIDs {
            requirements[uniqueID] = .motion
        }
        return requirements
    }()

    var title: String {
        switch self {
        case .location:
            return L10n.SettingsSensors.Permissions.Location.title
        case .notification:
            return L10n.SettingsSensors.Permissions.Notification.title
        case .motion:
            return L10n.SettingsSensors.Permissions.Motion.title
        case .focus:
            return L10n.SettingsSensors.Permissions.Focus.title
        case .camera:
            return L10n.SettingsSensors.Permissions.Camera.title
        case .microphone:
            return L10n.SettingsSensors.Permissions.Microphone.title
        case .speech:
            return L10n.SettingsSensors.Permissions.Speech.title
        case .bluetooth:
            return L10n.SettingsSensors.Permissions.Bluetooth.title
        case .localNetwork:
            return L10n.SettingsSensors.Permissions.LocalNetwork.title
        case .calendar:
            return L10n.SettingsSensors.Permissions.Calendar.title
        case .mediaLibrary:
            return L10n.SettingsSensors.Permissions.MediaLibrary.title
        }
    }

    var usageDescription: String {
        switch self {
        case .location:
            return L10n.SettingsSensors.Permissions.Location.usage
        case .notification:
            return L10n.SettingsSensors.Permissions.Notification.usage
        case .motion:
            return L10n.SettingsSensors.Permissions.Motion.usage
        case .focus:
            return L10n.SettingsSensors.Permissions.Focus.usage
        case .camera:
            return L10n.SettingsSensors.Permissions.Camera.usage
        case .microphone:
            return L10n.SettingsSensors.Permissions.Microphone.usage
        case .speech:
            return L10n.SettingsSensors.Permissions.Speech.usage
        case .bluetooth:
            return L10n.SettingsSensors.Permissions.Bluetooth.usage
        case .localNetwork:
            return L10n.SettingsSensors.Permissions.LocalNetwork.usage
        case .calendar:
            return L10n.SettingsSensors.Permissions.Calendar.usage
        case .mediaLibrary:
            return L10n.SettingsSensors.Permissions.MediaLibrary.usage
        }
    }

    var icon: MaterialDesignIcons {
        switch self {
        case .location:
            return .mapMarkerOutlineIcon
        case .notification:
            return .bellOutlineIcon
        case .motion:
            return .runIcon
        case .focus:
            return .powerSleepIcon
        case .camera:
            return .cameraIcon
        case .microphone:
            return .microphoneIcon
        case .speech:
            return .microphoneMessageIcon
        case .bluetooth:
            return .bluetoothIcon
        case .localNetwork:
            return .lanIcon
        case .calendar:
            return .calendarIcon
        case .mediaLibrary:
            return .musicIcon
        }
    }
}
