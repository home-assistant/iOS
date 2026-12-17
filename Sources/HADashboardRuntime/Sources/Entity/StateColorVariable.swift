/// The theme's variables an entity's colour is read from when nothing about its domain names
/// another, by the names the frontend gives them.
public enum StateColorVariable: String, CaseIterable, Sendable {
    /// What an active entity is drawn in when nothing gives it a colour of its own.
    case icon = "--state-icon-color"
    /// What an entity at rest is drawn in.
    case inactive = "--state-inactive-color"
    case unavailable = "--state-unavailable-color"
    case batteryHigh = "--state-sensor-battery-high-color"
    case batteryMedium = "--state-sensor-battery-medium-color"
    case batteryLow = "--state-sensor-battery-low-color"
}
