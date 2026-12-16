import Foundation
import HADashboardKit

/// The words the home dashboard strategy writes into the dashboard it generates.
///
/// The frontend takes these from its own translations, which the app has no access to. The
/// defaults are the frontend's English; the app passes its localized ones.
public struct HomeDashboardStrings: Equatable, Sendable {
    public var areas = "Areas"
    public var otherAreas = "Other areas"
    public var devices = "Devices"
    public var favorites = "Favorites"
    public var summaries = "Summaries"
    public var scenes = "Scenes"
    public var automations = "Automations"
    public var others = "Others"
    public var unnamedDevice = "Unnamed device"

    /// The greeting over the overview. `{user}` stands for the user's name.
    public var welcomeUser = "Welcome {user}"
    public var welcomeTitle = "No devices here yet"
    public var welcomeContent = "Add lights, switches, sensors, or other smart home devices to get started."
    public var welcomeAddDevice = "Add new device"
    public var welcomeEditAreas = "Edit areas"

    public var lights = "Lights"
    public var climate = "Climate"
    public var security = "Security"
    public var maintenance = "Maintenance"
    public var mediaPlayers = "Media players"
    public var otherMediaPlayers = "Other media players"
    public var weather = "Weather"
    public var energy = "Today's energy"
    public var alerts = "Alerts"
    public var persons = "Presence"

    /// The button a room's lights heading shows while they are all off.
    public var otherLights = "Other lights"
    public var otherDevices = "Other devices"
    public var activeAlerts = "Active alerts"
    public var activity = "Activity"
    public var temperature = "Temperature"
    public var humidity = "Humidity"
    public var lightsOff = "Off"
    /// The button a room's lights heading shows while any is on.
    public var lightsOn = "On"
    /// What the "Off" button says to VoiceOver. `{area}` stands for the area's name.
    public var turnOnLightsInArea = "Off, turn on all lights in {area}"
    /// What the "On" button says to VoiceOver. `{area}` stands for the area's name.
    public var turnOffLightsInArea = "On, turn off all lights in {area}"

    public var areaNoDevicesTitle = "This is a blank canvas"
    public var areaNoDevicesContent = "Add your smart lights, switches, or sensors to this area to get started."
    public var areaAddDevice = "Add new device"
    public var areaAssignDevice = "Assign existing device"

    public var assignArea = "Assign area"
    public var allOrganizedTitle = "All devices are organized"
    public var allOrganizedContent = "There are no unassigned devices left. All devices are organized into areas."

    public var commonControlsNotLoaded = "Usage Prediction integration is not loaded."
    public var commonControlsNoData =
        "This place will soon fill up with the entities you use most often, based on your activity."

    public init() {}

    /// The name of a summary: the frontend's `getSummaryLabel`.
    public func label(for summary: HomeSummary) -> String {
        switch summary {
        case .alerts: return alerts
        case .light: return lights
        case .climate: return climate
        case .security: return security
        case .mediaPlayers: return mediaPlayers
        case .maintenance: return maintenance
        case .energy: return energy
        case .persons: return persons
        case .unknown: return ""
        }
    }
}
