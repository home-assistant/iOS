import Foundation

/// The part of a CSS media query a `screen` condition uses: a width range.
///
/// The dashboard editor only ever writes `(min-width: 768px)`, `(max-width: 767px)` or both joined
/// with `and`, so that is what is understood. Anything else does not match.
struct LovelaceMediaQuery {
    private let minWidth: Double?
    private let maxWidth: Double?
    private let isUnderstood: Bool

    init(_ query: String) {
        var minWidth: Double?
        var maxWidth: Double?
        var isUnderstood = true
        for part in query.lowercased().components(separatedBy: " and ") {
            let feature = part.trimmingCharacters(in: CharacterSet(charactersIn: "() "))
            let pieces = feature.split(separator: ":").map { $0.trimmingCharacters(in: .whitespaces) }
            guard pieces.count == 2, pieces[1].hasSuffix("px"), let value = Double(pieces[1].dropLast(2)) else {
                isUnderstood = false
                continue
            }
            switch pieces[0] {
            case "min-width":
                minWidth = value
            case "max-width":
                maxWidth = value
            default:
                isUnderstood = false
            }
        }
        self.minWidth = minWidth
        self.maxWidth = maxWidth
        self.isUnderstood = isUnderstood
    }

    func matches(width: Double) -> Bool {
        guard isUnderstood else {
            return false
        }
        return (minWidth.map { width >= $0 } ?? true) && (maxWidth.map { width <= $0 } ?? true)
    }
}
