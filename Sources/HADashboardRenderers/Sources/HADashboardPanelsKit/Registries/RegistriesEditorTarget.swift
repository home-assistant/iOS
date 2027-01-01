import Foundation

/// What a registry's editor is opened on: something new, or an item of the list.
enum RegistriesEditorTarget<Item>: Identifiable {
    case new
    case existing(id: String, Item)

    var id: String {
        switch self {
        case .new: "new"
        case let .existing(id, _): "existing-\(id)"
        }
    }

    var item: Item? {
        if case let .existing(_, item) = self {
            return item
        }
        return nil
    }
}
