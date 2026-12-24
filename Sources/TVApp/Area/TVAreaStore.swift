import Foundation

/// Keeps which area of a home this Apple TV is in.
struct TVAreaStore {
    enum Choice: Equatable {
        /// In none of them, or the user would rather not say.
        case none
        case area(id: String)
    }

    let serverId: String
    var defaults: UserDefaults = .standard

    private var key: String {
        "area-\(serverId)"
    }

    /// `nil` until the user has been asked.
    var choice: Choice? {
        guard let id = defaults.string(forKey: key) else {
            return nil
        }
        return id.isEmpty ? Choice.none : .area(id: id)
    }

    func save(_ choice: Choice) {
        switch choice {
        case .none: defaults.set("", forKey: key)
        case let .area(id): defaults.set(id, forKey: key)
        }
    }

    /// So that whoever signs in next is asked.
    func remove() {
        defaults.removeObject(forKey: key)
    }
}
