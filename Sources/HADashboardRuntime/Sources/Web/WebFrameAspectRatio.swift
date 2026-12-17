import Foundation

/// How tall a framed web page is for its width, as a card's `aspect_ratio` says it: the
/// frontend's `parseAspectRatio`, which takes `16x9`, `16:9`, `1.78`, `1.78:1` and `50%`.
public enum WebFrameAspectRatio {
    /// What `hui-iframe-card` uses when its configuration says nothing: half as tall as wide.
    public static let defaultHeightOverWidth = 0.5

    /// The height over the width, or `nil` for text that is none of the forms above or that
    /// names a side of no length.
    public static func heightOverWidth(_ text: String?) -> Double? {
        guard let text = text?.trimmingCharacters(in: .whitespaces), !text.isEmpty else {
            return nil
        }
        if text.hasSuffix("%") {
            guard let percentage = number(text.dropLast()), percentage > 0 else {
                return nil
            }
            return percentage / 100
        }
        let sides = text.split(omittingEmptySubsequences: false) { $0 == ":" || $0 == "x" }
        guard sides.count <= 2, let width = number(sides[0]), width > 0 else {
            return nil
        }
        let height = sides.count == 2 ? number(sides[1]) : 1
        guard let height, height > 0 else {
            return nil
        }
        return height / width
    }

    /// A plain decimal number, as the frontend's pattern takes them: digits with at most one
    /// point, and nothing else.
    private static func number(_ text: some StringProtocol) -> Double? {
        let text = text.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty, text.allSatisfy({ $0.isASCII && ($0.isNumber || $0 == ".") }),
              text.filter({ $0 == "." }).count <= 1, text != "." else {
            return nil
        }
        return Double(text.hasPrefix(".") ? "0" + text : text)
    }
}
