import Foundation

/// How a view lays out its content: the view's `type`.
public enum LovelaceViewType: String, Equatable, Sendable {
    /// Sections of cards on a twelve-column grid. What every generated dashboard uses.
    case sections
    /// Cards flowed into columns by their size. The frontend's default for a view without a type.
    case masonry
    /// One card filling the view.
    case panel
    /// Two columns, one wide and one narrow.
    case sidebar
    case unknown

    init(value: LovelaceValue) {
        if let type = value["type"]?.stringValue {
            self = LovelaceViewType(rawValue: type) ?? .unknown
        } else if value["panel"]?.boolValue == true {
            self = .panel
        } else {
            self = .masonry
        }
    }
}
