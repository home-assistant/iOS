import Foundation

/// Whether an event is sure to happen. Only a tentative one is drawn differently: most
/// integrations report none.
public enum CalendarEventStatus: String, CaseIterable, Sendable {
    case confirmed
    case tentative
    case unknown

    public init(value: String?) {
        self = value.flatMap(Self.init(rawValue:)) ?? .unknown
    }
}
