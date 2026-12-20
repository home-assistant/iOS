import HAKit

/// One reading of a plant card: what it is, where its value comes from, its unit, and whether the
/// plant reports it as a problem.
public struct PlantStatusReading: Equatable, Sendable {
    public let attribute: PlantAttribute
    /// The sensor the plant reads it from, whose state is shown when it is known.
    public let sensorEntityId: String?
    /// The value the plant itself holds, shown when the sensor is not known.
    public let value: String
    public let unit: String?
    public let isProblem: Bool

    /// The readings a plant has, in the frontend's order.
    public static func readings(of plant: HAEntity) -> [PlantStatusReading] {
        let attributes = plant.attributes.dictionary
        let problem = attributes["problem"] as? String ?? ""
        let sensors = attributes["sensors"] as? [String: Any] ?? [:]
        let units = attributes["unit_of_measurement_dict"] as? [String: Any] ?? [:]
        return PlantAttribute.allCases.compactMap { attribute in
            guard let raw = attributes[attribute.rawValue] else {
                return nil
            }
            return PlantStatusReading(
                attribute: attribute,
                sensorEntityId: sensors[attribute.rawValue] as? String,
                value: "\(raw)",
                unit: units[attribute.rawValue] as? String,
                isProblem: problem.contains(attribute.rawValue)
            )
        }
    }
}
