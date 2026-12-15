import Foundation

/// The `sensor` card: a sensor's value, over a graph of its recent past when asked for one.
/// `SensorCardConfig` in the frontend.
public struct LovelaceSensorCard: Equatable, Sendable {
    public let entity: String
    public let name: LovelaceEntityContent?
    public let icon: String?
    public let color: String?
    public let unit: String?
    /// Whether the card asks for its line graph.
    public let showsGraph: Bool
    /// How far back the graph goes.
    public let hoursToShow: Int

    public init?(value: LovelaceValue) {
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.entity = entity
        self.name = LovelaceEntityContent(name: value["name"])
        self.icon = value["icon"]?.stringValue
        self.color = value["color"]?.stringValue
        self.unit = value["unit"]?.stringValue
        self.showsGraph = value["graph"]?.stringValue == "line"
        self.hoursToShow = value["hours_to_show"]?.intValue ?? 24
    }
}
