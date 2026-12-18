import Foundation

/// A calendar of the calendar page (`getCalendars`): which one, what it is called, its colour by
/// its place among them, and what it allows.
public struct CalendarSource: Identifiable, Equatable, Sendable {
    public var id: String {
        entityId
    }

    public let entityId: String
    public let name: String
    /// The frontend's `--color-<n>`, from 1, by the calendar's place.
    public let colorIndex: Int
    /// Its `supported_features`.
    public let features: Int

    public init(entityId: String, name: String, colorIndex: Int, features: Int = 0) {
        self.entityId = entityId
        self.name = name
        self.colorIndex = colorIndex
        self.features = features
    }

    public func supports(_ feature: CalendarEntityFeature) -> Bool {
        feature.isSupported(by: features)
    }
}
