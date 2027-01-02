import Foundation

/// What the card does when the control is tapped, as far as a widget cares.
enum WidgetPictureElementsControlAction: String, Codable {
    /// Toggles the entity.
    case toggle
    /// Shows the details of the entity: what a card does unless it is told otherwise.
    case openEntity
    /// Something a widget can't do, such as asking for confirmation. Opens the entity instead.
    case other
    case unknown

    init(from decoder: Decoder) throws {
        let rawValue = try decoder.singleValueContainer().decode(String.self)
        self = Self(rawValue: rawValue) ?? .unknown
    }
}
