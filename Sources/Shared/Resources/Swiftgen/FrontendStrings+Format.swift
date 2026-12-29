import Foundation

public extension FrontendStrings {
    /// Fills in a string that has arguments or plurals: the accessors return those as the frontend
    /// writes them, for example `{count, plural, one {# device} other {# devices}}`.
    static func format(_ message: String, _ values: [String: any CustomStringConvertible]) -> String {
        FrontendMessageFormatter(language: language(of: message))
            .string(from: message, values: values)
    }

    /// The language a message's plurals follow. One the frontend has no translation of is in English in
    /// every language, and takes the English forms.
    static func language(
        of message: String,
        preferred: String = Bundle.main.preferredLocalizations.first ?? "en"
    ) -> String {
        englishPlurals.contains(message) ? "en" : preferred
    }

    private static let englishPlurals = LocalizedManager.englishFrontendPlurals()
}
