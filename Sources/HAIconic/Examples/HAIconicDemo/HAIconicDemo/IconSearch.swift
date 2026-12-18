import Foundation

/// Matches what is typed in the search field against the font's icon names, accepting the
/// spelling the frontend and the server use (`mdi:weather-sunny`) as well as the font's own
/// (`weather_sunny`).
enum IconSearch {
    private static let prefixes = ["mdi:", "hass:"]

    /// The text as the font spells names: lower case, words joined with underscores, no prefix.
    static func normalized(_ text: String) -> String {
        var query = text.trimmingCharacters(in: .whitespaces).lowercased()
        if let prefix = prefixes.first(where: { query.hasPrefix($0) }) {
            query.removeFirst(prefix.count)
        }
        return query.replacingOccurrences(of: "-", with: "_").replacingOccurrences(of: " ", with: "_")
    }

    static func matches(name: String, query: String) -> Bool {
        let query = normalized(query)
        return query.isEmpty || name.contains(query)
    }

    /// How the frontend writes the name in a dashboard or an entity's `icon` attribute.
    static func frontendName(of name: String) -> String {
        "mdi:" + name.replacingOccurrences(of: "_", with: "-")
    }
}
