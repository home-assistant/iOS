import Foundation

public extension FrontendStrings {
    /// Fills in a string that has arguments or plurals: the accessors return those as the frontend
    /// writes them, for example `{count, plural, one {# device} other {# devices}}`.
    static func format(_ message: String, _ values: [String: any CustomStringConvertible]) -> String {
        FrontendMessageFormatter(language: Bundle.main.preferredLocalizations.first ?? "en")
            .string(from: message, values: values)
    }
}
