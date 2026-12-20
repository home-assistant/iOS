/// A reading a plant card shows, by the attribute of the plant it is read from, in the frontend's
/// order (`SENSOR_ICONS`).
public enum PlantAttribute: String, CaseIterable, Sendable {
    case moisture
    case temperature
    case brightness
    case conductivity
    case battery

    /// Its icon; the battery's shows its level instead (``BatteryLevel/icon(level:)``).
    public var icon: MaterialDesignIcons {
        switch self {
        case .moisture: .waterPercentIcon
        case .temperature: .thermometerIcon
        case .brightness: .whiteBalanceSunnyIcon
        case .conductivity: .sproutIcon
        case .battery: .batteryIcon
        }
    }
}
