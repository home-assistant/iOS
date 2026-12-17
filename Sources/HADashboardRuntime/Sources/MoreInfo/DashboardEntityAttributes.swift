import Foundation
import HAKit

/// Reads an entity's attributes as the types a control needs.
///
/// Numbers come through `NSNumber`: the server sends a whole number as `20`, which a cast straight
/// to `Double` turns into nothing.
public struct DashboardEntityAttributes {
    private let dictionary: [String: Any]

    public init(_ entity: HAEntity?) {
        self.dictionary = entity?.attributes.dictionary ?? [:]
    }

    public func number(_ key: String) -> Double? {
        (dictionary[key] as? NSNumber)?.doubleValue
    }

    public func string(_ key: String) -> String? {
        dictionary[key] as? String
    }

    public func bool(_ key: String) -> Bool? {
        dictionary[key] as? Bool
    }

    public func strings(_ key: String) -> [String] {
        dictionary[key] as? [String] ?? []
    }

    public func numbers(_ key: String) -> [Double] {
        (dictionary[key] as? [Any])?.compactMap { ($0 as? NSNumber)?.doubleValue } ?? []
    }

    /// A moment the server wrote as ISO 8601 text.
    public func date(_ key: String) -> Date? {
        guard let text = string(key) else {
            return dictionary[key] as? Date
        }
        return Self.fractionalFormatter.date(from: text) ?? Self.formatter.date(from: text)
    }

    private static let formatter = ISO8601DateFormatter()
    private static let fractionalFormatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    /// Whether the entity's `supported_features` has `feature`'s bit set.
    /// The entity's `supported_features`, a set of bits each domain gives its own meaning.
    public var supportedFeatures: Int {
        Int(number("supported_features") ?? 0)
    }

    public func supports(_ feature: Int) -> Bool {
        (Int(number("supported_features") ?? 0) & feature) != 0
    }
}
