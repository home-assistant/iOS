import Foundation

/// How often each colour appears in a picture, with colours reduced to five bits a channel:
/// `@vibrant/image`'s `Histogram`.
struct ArtworkColorHistogram {
    /// The bits kept of each channel.
    static let significantBits = 5
    /// How far a channel is shifted to keep them.
    static let shift = 8 - significantBits

    private(set) var counts: [Int]
    private(set) var redRange: ClosedRange<Int>
    private(set) var greenRange: ClosedRange<Int>
    private(set) var blueRange: ClosedRange<Int>

    /// - Parameter pixels: the picture as RGBA bytes. A fully transparent pixel is not counted.
    /// - Returns: `nil` for a picture with nothing to count.
    init?(pixels: [UInt8]) {
        var counts = [Int](repeating: 0, count: 1 << (3 * Self.significantBits))
        var minimum = (red: Int.max, green: Int.max, blue: Int.max)
        var maximum = (red: 0, green: 0, blue: 0)
        var counted = 0
        var offset = 0
        while offset + 3 < pixels.count {
            defer { offset += 4 }
            guard pixels[offset + 3] != 0 else {
                continue
            }
            let red = Int(pixels[offset]) >> Self.shift
            let green = Int(pixels[offset + 1]) >> Self.shift
            let blue = Int(pixels[offset + 2]) >> Self.shift
            counts[Self.index(red: red, green: green, blue: blue)] += 1
            counted += 1
            minimum = (min(minimum.red, red), min(minimum.green, green), min(minimum.blue, blue))
            maximum = (max(maximum.red, red), max(maximum.green, green), max(maximum.blue, blue))
        }
        guard counted > 0 else {
            return nil
        }
        self.counts = counts
        self.redRange = minimum.red ... maximum.red
        self.greenRange = minimum.green ... maximum.green
        self.blueRange = minimum.blue ... maximum.blue
    }

    static func index(red: Int, green: Int, blue: Int) -> Int {
        (red << (2 * significantBits)) + (green << significantBits) + blue
    }

    func count(red: Int, green: Int, blue: Int) -> Int {
        counts[Self.index(red: red, green: green, blue: blue)]
    }
}
