import Foundation

/// The action a `perform-action` tap runs: which one, on what, with what data.
public struct LovelaceServiceCall: Equatable, Sendable {
    public let domain: String
    public let service: String
    /// The `target` mapping: `entity_id`, `device_id`, `area_id`, `floor_id` or `label_id`.
    public let target: LovelaceValue?
    public let data: LovelaceValue?

    public init(domain: String, service: String, target: LovelaceValue? = nil, data: LovelaceValue? = nil) {
        self.domain = domain
        self.service = service
        self.target = target
        self.data = data
    }

    init?(value: LovelaceValue) {
        // `service` and `service_data` are the names from before actions were called actions.
        let name = value["perform_action"]?.stringValue ?? value["service"]?.stringValue
        guard let parts = name?.split(separator: ".", maxSplits: 1), parts.count == 2 else {
            return nil
        }
        self.init(
            domain: String(parts[0]),
            service: String(parts[1]),
            target: value["target"],
            data: value["data"] ?? value["service_data"]
        )
    }
}
