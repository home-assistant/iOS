import Foundation

/// An entity the user marked as a security alert: the frontend's `SecurityAlertEntityConfig`.
public struct SecurityAlertEntity: Equatable, Sendable {
    public let entity: String
    /// The severity the user picked. `nil` leaves it to the entity's kind.
    public let severity: SecurityAlertSeverity?

    public init(entity: String, severity: SecurityAlertSeverity? = nil) {
        self.entity = entity
        self.severity = severity
    }

    /// Reads the list a card or a strategy's options hold under `alert_entities`.
    public static func list(from value: LovelaceValue?) -> [SecurityAlertEntity] {
        (value?.arrayValue ?? []).compactMap { item in
            guard let entity = item["entity"]?.stringValue else {
                return nil
            }
            return SecurityAlertEntity(
                entity: entity,
                severity: item["severity"]?.stringValue.map { SecurityAlertSeverity(rawValue: $0) ?? .unknown }
            )
        }
    }

    /// The entry as configuration, the way it is written.
    public var value: LovelaceValue {
        ["entity": .string(entity), "severity": LovelaceValue(severity?.rawValue)]
    }
}
