import Foundation

/// The code being typed for an alarm.
public struct WatchEntityCodeEntry: Equatable {
    public enum Key: Hashable {
        case digit(Int)
        case delete
        case submit
    }

    public private(set) var code = ""

    public init() {}

    /// The keys in the order they are laid out, three to a row.
    public static let keys: [Key] = (1 ... 9).map(Key.digit) + [.delete, .digit(0), .submit]

    /// Takes a key. Returns the code when it was the one that submits it.
    public mutating func press(_ key: Key) -> String? {
        switch key {
        case let .digit(digit):
            code += "\(digit)"
            return nil
        case .delete:
            code = String(code.dropLast())
            return nil
        case .submit:
            return code.isEmpty ? nil : code
        }
    }
}
