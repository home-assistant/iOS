import Foundation

/// A line of text about an entity, as a card's `primary` or `secondary` configures it: the
/// frontend's `EntityContent`.
public enum LovelaceEntityContent: Equatable, Sendable {
    /// `false` or empty: the line is not shown.
    case hidden
    /// A fixed text.
    case text(String)
    /// Pieces joined with a separator dot.
    case parts([LovelaceEntityContentPart])

    init?(value: LovelaceValue?) {
        guard let value else {
            return nil
        }
        switch value {
        case .bool(false):
            self = .hidden
        case let .string(text):
            self = text.isEmpty ? .hidden : .text(text)
        case let .array(parts):
            self = parts.isEmpty ? .hidden : .parts(parts.map(LovelaceEntityContentPart.init(value:)))
        default:
            return nil
        }
    }

    /// Reads the deprecated `name` option: a string, one name item or a list of them.
    init?(name value: LovelaceValue?) {
        guard let value else {
            return nil
        }
        switch value {
        case let .string(text):
            self = .text(text)
        case let .array(items):
            self = .parts(items.map(LovelaceEntityContentPart.init(nameItem:)))
        case .object:
            self = .parts([LovelaceEntityContentPart(nameItem: value)])
        default:
            return nil
        }
    }

    /// Reads the deprecated `state_content` option: one word or a list of them.
    init?(stateContent value: LovelaceValue?) {
        guard let words = value?.stringArrayValue else {
            return nil
        }
        self = .parts(words.map(LovelaceEntityContentPart.init(stateContent:)))
    }
}
