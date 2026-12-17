/// How a player repeats what it plays: the values of its `repeat` attribute.
enum MediaRepeatMode: String, CaseIterable {
    case off
    case all
    case one

    /// The mode a tap on the repeat button moves to: off, all, one, and round again.
    var next: MediaRepeatMode {
        switch self {
        case .off: .all
        case .all: .one
        case .one: .off
        }
    }
}
