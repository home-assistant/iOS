import Foundation

/// The `clock` card: the time, in the server's time zone or one of its own. `ClockCardConfig` in
/// the frontend.
public struct LovelaceClockCard: Equatable, Sendable {
    public let title: String?
    public let size: LovelaceClockSize
    /// Whether the card asks for hands on a face rather than digits.
    public let isAnalog: Bool
    public let showsSeconds: Bool
    /// An IANA name; `nil` is the server's time zone.
    public let timeZone: String?
    public let hasBackground: Bool
    public let showsDate: Bool

    public init(value: LovelaceValue) {
        self.title = value["title"]?.stringValue
        self.size = value["clock_size"]?.stringValue.map { LovelaceClockSize(rawValue: $0) ?? .unknown } ?? .small
        self.isAnalog = value["clock_style"]?.stringValue == "analog"
        self.showsSeconds = value["show_seconds"]?.boolValue ?? false
        self.timeZone = value["time_zone"]?.stringValue
        self.hasBackground = !(value["no_background"]?.boolValue ?? false)
        self.showsDate = value["date_format"] != nil
    }
}
