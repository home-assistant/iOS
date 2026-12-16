import Foundation

/// The `alert` card: an entity that needs attention, in the colour of how badly.
/// `AlertCardConfig` in the frontend.
public struct LovelaceAlertCard: Equatable, Sendable {
    public let entity: String
    /// A colour name of the frontend's: `red` for an alert, `amber` for a warning.
    public let alertColor: String?

    public init?(value: LovelaceValue) {
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.entity = entity
        self.alertColor = value["alert_color"]?.stringValue
    }
}
