import CoreGraphics

/// Reads the commands and numbers of an SVG path, which may run into one another: `1.5-2` is two
/// numbers, and so is `.5.5`.
struct SVGPathScanner {
    private let characters: [Character]
    private var index = 0

    init(_ text: String) {
        self.characters = Array(text)
    }

    var isAtEnd: Bool {
        mutating get {
            skipSeparators()
            return index >= characters.count
        }
    }

    private mutating func skipSeparators() {
        while index < characters.count, characters[index].isWhitespace || characters[index] == "," {
            index += 1
        }
    }

    /// The command letter at the cursor, when there is one: the same command is otherwise repeated.
    mutating func command() -> Character? {
        skipSeparators()
        guard index < characters.count, characters[index].isLetter, characters[index].lowercased() != "e" else {
            return nil
        }
        defer { index += 1 }
        return characters[index]
    }

    mutating func number() -> CGFloat? {
        skipSeparators()
        var text = ""
        var hasPoint = false
        var hasExponent = false
        while index < characters.count {
            let character = characters[index]
            if character.isNumber {
                text.append(character)
            } else if character == "-" || character == "+" {
                // A sign starts a number, or follows the `e` of an exponent.
                guard text.isEmpty || text.last?.lowercased() == "e" else { break }
                text.append(character)
            } else if character == ".", !hasPoint, !hasExponent {
                hasPoint = true
                text.append(character)
            } else if character.lowercased() == "e", !hasExponent, !text.isEmpty {
                hasExponent = true
                text.append(character)
            } else {
                break
            }
            index += 1
        }
        return Double(text).map { CGFloat($0) }
    }

    mutating func point(from origin: CGPoint) -> CGPoint? {
        guard let x = number(), let y = number() else { return nil }
        return CGPoint(x: origin.x + x, y: origin.y + y)
    }
}
