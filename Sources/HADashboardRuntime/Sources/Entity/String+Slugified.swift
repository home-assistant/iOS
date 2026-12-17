import Foundation

public extension String {
    /// The string as part of an identifier: lower case, with everything that is not a letter or a
    /// digit turned into one underscore. The frontend's `slugify`, for the states the server
    /// sends, which are written in Latin letters: it does not transliterate other scripts.
    var slugified: String {
        guard !isEmpty else {
            return ""
        }
        let folded = folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "en_US"))
            .lowercased()
            // A comma between two digits groups a number, and goes without leaving a gap.
            .replacingOccurrences(of: #"(\d),(?=\d)"#, with: "$1", options: .regularExpression)
        let pieces = folded.split(whereSeparator: { !($0.isASCII && ($0.isLetter || $0.isNumber)) })
        let slug = pieces.joined(separator: "_")
        return slug.isEmpty ? "unknown" : slug
    }
}
