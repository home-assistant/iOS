import CoreGraphics
import Foundation

/// Tokenizer shared by path data, transform lists, dash arrays and other number lists.
struct SVGNumberScanner {
    private let scalars: [Unicode.Scalar]
    private var index = 0

    init(_ string: String) {
        self.scalars = Array(string.unicodeScalars)
    }

    var isAtEnd: Bool { index >= scalars.count }

    mutating func skipSeparators() {
        while index < scalars.count, scalars[index] == "," || CharacterSet.whitespacesAndNewlines
            .contains(scalars[index]) {
            index += 1
        }
    }

    func peekCommand() -> Character? {
        guard index < scalars.count else { return nil }
        let scalar = scalars[index]
        return "MmLlHhVvCcSsQqTtAaZz".unicodeScalars.contains(scalar) ? Character(scalar) : nil
    }

    mutating func scanCommand() -> Character? {
        guard let command = peekCommand() else { return nil }
        index += 1
        return command
    }

    /// Arc flags are a single `0` or `1` and may be written without separators (`a1 1 0 01 5 5`).
    mutating func scanFlag() throws -> Bool {
        skipSeparators()
        guard index < scalars.count, scalars[index] == "0" || scalars[index] == "1" else {
            throw SVGParser.Error.invalid("expected an arc flag")
        }
        defer { index += 1 }
        return scalars[index] == "1"
    }

    mutating func scanNumber() throws -> CGFloat {
        skipSeparators()
        let start = index
        if index < scalars.count, scalars[index] == "-" || scalars[index] == "+" {
            index += 1
        }
        var sawDigit = false
        var sawDot = false
        while index < scalars.count {
            let scalar = scalars[index]
            if CharacterSet.decimalDigits.contains(scalar) {
                sawDigit = true
            } else if scalar == ".", !sawDot {
                sawDot = true
            } else {
                break
            }
            index += 1
        }
        if sawDigit, index < scalars.count, scalars[index] == "e" || scalars[index] == "E" {
            var lookahead = index + 1
            if lookahead < scalars.count, scalars[lookahead] == "-" || scalars[lookahead] == "+" {
                lookahead += 1
            }
            if lookahead < scalars.count, CharacterSet.decimalDigits.contains(scalars[lookahead]) {
                index = lookahead
                while index < scalars.count, CharacterSet.decimalDigits.contains(scalars[index]) {
                    index += 1
                }
            }
        }
        let token = String(String.UnicodeScalarView(scalars[start ..< index]))
        guard sawDigit, let value = Double(token) else {
            index = start
            throw SVGParser.Error.invalid("expected a number at \(start)")
        }
        return CGFloat(value)
    }

    /// Reads every remaining number (for dash arrays, `viewBox`, transform arguments).
    mutating func scanNumbers() throws -> [CGFloat] {
        var numbers: [CGFloat] = []
        skipSeparators()
        while !isAtEnd {
            try numbers.append(scanNumber())
            skipSeparators()
        }
        return numbers
    }
}
