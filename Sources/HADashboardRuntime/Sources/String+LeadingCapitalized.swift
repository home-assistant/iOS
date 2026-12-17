import Foundation

public extension String {
    /// The text with its first letter in upper case and the rest as it is.
    var leadingCapitalized: String {
        guard let first else {
            return self
        }
        return first.uppercased() + dropFirst()
    }
}
