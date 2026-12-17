import Foundation

/// The frontend's own translation keys that the ported code reads through `hass.localize`.
///
/// Words that integrations translate ("Detected", "Heat") come from the server and are looked up
/// by key string. These few belong to the frontend itself, so the server does not have them: each
/// has its English text here, and the caller can supply its own translation.
public enum FrontendStringKey: String, CaseIterable, Hashable, Sendable {
    case stateDefaultUnknown = "state.default.unknown"
    case stateDefaultUnavailable = "state.default.unavailable"
    case updatePreparing = "ui.card.update.preparing"
    case updateInstalling = "ui.card.update.installing"
    /// Carries the placeholder `{progress}`.
    case updateInstallingWithProgress = "ui.card.update.installing_with_progress"
    case attributeNameAssumedState = "ui.components.attributes.names.assumed_state"
    case attributeNameAttribution = "ui.components.attributes.names.attribution"
    case attributeNameDeviceClass = "ui.components.attributes.names.device_class"
    case attributeNameEntityPicture = "ui.components.attributes.names.entity_picture"
    case attributeNameFriendlyName = "ui.components.attributes.names.friendly_name"
    case attributeNameIcon = "ui.components.attributes.names.icon"
    case attributeNameSupportedFeatures = "ui.components.attributes.names.supported_features"
    case attributeNameUnitOfMeasurement = "ui.components.attributes.names.unit_of_measurement"
    case timestampInvalid = "ui.panel.lovelace.components.timestamp-display.invalid"
    case timestampInvalidFormat = "ui.panel.lovelace.components.timestamp-display.invalid_format"

    /// The placeholder of `updateInstallingWithProgress`.
    static let progressPlaceholder = "{progress}"

    /// The text of the frontend's `src/translations/en.json`.
    public var englishDefault: String {
        switch self {
        case .stateDefaultUnknown: return "Unknown"
        case .stateDefaultUnavailable: return "Unavailable"
        case .updatePreparing: return "Preparing"
        case .updateInstalling: return "Installing"
        case .updateInstallingWithProgress: return "Installing ({progress}%)"
        case .attributeNameAssumedState: return "Assumed state"
        case .attributeNameAttribution: return "Attribution"
        case .attributeNameDeviceClass: return "Device class"
        case .attributeNameEntityPicture: return "Entity picture"
        case .attributeNameFriendlyName: return "Friendly name"
        case .attributeNameIcon: return "Icon"
        case .attributeNameSupportedFeatures: return "Supported features"
        case .attributeNameUnitOfMeasurement: return "Unit of measurement"
        case .timestampInvalid: return "Invalid timestamp"
        case .timestampInvalidFormat: return "Invalid display format"
        }
    }

    /// The key of the state the frontend has its own word for: `unknown` and `unavailable`.
    static func stateDefault(_ state: KnownEntityState) -> FrontendStringKey? {
        switch state {
        case .unknown: return .stateDefaultUnknown
        case .unavailable: return .stateDefaultUnavailable
        case .on, .off, .idle, .active, .paused: return nil
        }
    }

    /// The key of an attribute every entity can have, which no integration translates
    /// (`ui.components.attributes.names.<attribute>`), or `nil` when the frontend has none for it.
    static func attributeName(_ attribute: String) -> FrontendStringKey? {
        FrontendStringKey(rawValue: "ui.components.attributes.names.\(attribute)")
    }
}
