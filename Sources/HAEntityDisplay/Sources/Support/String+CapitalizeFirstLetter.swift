import Foundation

extension String {
    /// The string with its first letter in upper case and the rest as it is, the frontend's
    /// `capitalizeFirstLetter` (`src/common/string/capitalize-first-letter.ts`).
    ///
    /// It takes the first code point rather than the first character, as the frontend does.
    func capitalizingFirstLetter() -> String {
        guard let first = unicodeScalars.first else {
            return self
        }
        var rest = String.UnicodeScalarView()
        rest.append(contentsOf: unicodeScalars.dropFirst())
        return String(first).uppercased() + String(rest)
    }
}
