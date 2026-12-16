import Foundation
import HADashboardKit

/// An entry of the row of summaries and shortcuts on the home overview: the frontend's
/// `ShortcutItem`.
enum HomeShortcutItem: Equatable {
    /// One of the built-in summaries, which the user can hide but not remove.
    case summary(key: String, isHidden: Bool)
    /// A link the user added.
    case custom(path: String, label: String?, icon: String?, color: String?)

    /// The built-in summaries in the order they show when the user has not arranged them.
    static let defaultSummaryKeys = [
        "light",
        "climate",
        "security",
        "media_players",
        "maintenance",
        "weather",
        "energy",
    ]

    /// The saved list with the built-in summaries it does not mention appended, and the ones that
    /// no longer exist dropped: the frontend's `resolveShortcutItems`.
    static func resolve(_ saved: HADashboardValue?) -> [HomeShortcutItem] {
        var result: [HomeShortcutItem] = []
        var seenSummaryKeys: Set<String> = []
        for item in saved?.arrayValue ?? [] {
            if item["type"]?.stringValue == "summary" {
                guard let key = item["key"]?.stringValue, defaultSummaryKeys.contains(key),
                      !seenSummaryKeys.contains(key) else {
                    continue
                }
                seenSummaryKeys.insert(key)
                result.append(.summary(key: key, isHidden: item["hidden"]?.boolValue ?? false))
            } else if let path = item["path"]?.stringValue {
                result.append(.custom(
                    path: path,
                    label: item["label"]?.stringValue,
                    icon: item["icon"]?.stringValue,
                    color: item["color"]?.stringValue
                ))
            }
        }
        for key in defaultSummaryKeys where !seenSummaryKeys.contains(key) {
            result.append(.summary(key: key, isHidden: false))
        }
        return result
    }
}
