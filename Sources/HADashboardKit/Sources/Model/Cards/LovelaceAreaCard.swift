import Foundation

/// An area: the frontend's `AreaCardConfig`.
public struct LovelaceAreaCard: Equatable, Sendable {
    public let area: String
    public let name: String?
    public let color: String?
    public let displayType: LovelaceAreaCardDisplayType
    /// The device classes whose readings the card shows under the name, e.g. `temperature`.
    public let sensorClasses: [String]
    /// The binary sensor device classes the card flags when one is on, e.g. `moisture`.
    public let alertClasses: [String]
    public let isVertical: Bool
    public let features: [LovelaceCardFeature]
    public let tapAction: LovelaceAction?

    public init?(value: LovelaceValue) {
        guard let area = value["area"]?.stringValue else {
            return nil
        }
        self.area = area
        self.name = value["name"]?.stringValue
        self.color = value["color"]?.stringValue
        if let type = value["display_type"]?.stringValue {
            self.displayType = LovelaceAreaCardDisplayType(rawValue: type) ?? .unknown
        } else {
            // `show_camera` is the deprecated way to ask for the camera.
            self.displayType = value["show_camera"]?.boolValue == true ? .camera : .picture
        }
        self.sensorClasses = value["sensor_classes"]?.stringArrayValue ?? ["temperature", "humidity"]
        self.alertClasses = value["alert_classes"]?.stringArrayValue ?? ["moisture", "motion"]
        self.isVertical = value["vertical"]?.boolValue ?? false
        self.features = LovelaceCardFeature.list(from: value["features"])
        if let action = LovelaceAction(value: value["tap_action"]) {
            self.tapAction = action
        } else if let path = value["navigation_path"]?.stringValue {
            // From before the card had a tap action of its own.
            self.tapAction = .navigate(path: path, replace: false)
        } else {
            self.tapAction = nil
        }
    }
}
