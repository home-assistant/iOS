import Foundation

/// Reduces a picture to a few colours by median cut: `@vibrant/quantizer-mmcq`'s `MMCQ`, which is
/// what the frontend's `node-vibrant` runs.
enum ArtworkColorQuantizer {
    /// The share of the colours found by splitting the most populated boxes. The rest come from
    /// splitting by population and volume together.
    private static let fractionByPopulation = 0.75

    /// - Parameters:
    ///   - pixels: the picture as RGBA bytes.
    ///   - colorCount: how many colours to reduce it to, at most.
    /// - Returns: the colours in the order the frontend's quantizer hands them out. Empty for a
    ///   picture with nothing in it.
    static func swatches(pixels: [UInt8], colorCount: Int) -> [ArtworkSwatch] {
        guard colorCount >= 2, colorCount <= 256, let histogram = ArtworkColorHistogram(pixels: pixels) else {
            return []
        }
        var boxes = [ArtworkColorBox(histogram: histogram)]
        split(&boxes, until: Double(colorCount) * fractionByPopulation) { $0.count }
        // The frontend's quantizer asks for "what is left" here, which is fewer boxes than it
        // already has, so this pass only puts them in the order of the second measure.
        split(&boxes, until: Double(colorCount - boxes.count)) { $0.count * $0.volume }
        return boxes.reversed().map(\.average)
    }

    /// Splits the box with the highest priority until there are `target` boxes, or no box can be
    /// split any further. The boxes are left sorted by priority, lowest first.
    private static func split(
        _ boxes: inout [ArtworkColorBox],
        until target: Double,
        priority: (ArtworkColorBox) -> Int
    ) {
        sort(&boxes, by: priority)
        var lastCount = boxes.count
        while Double(boxes.count) < target {
            guard let box = boxes.popLast(), box.count > 0 else {
                break
            }
            let halves = box.split()
            guard let first = halves.first else {
                break
            }
            boxes.append(first)
            if halves.count > 1, halves[1].count > 0 {
                boxes.append(halves[1])
            }
            if boxes.count == lastCount {
                break
            }
            lastCount = boxes.count
            sort(&boxes, by: priority)
        }
        sort(&boxes, by: priority)
    }

    /// A stable sort, as JavaScript's is: boxes of equal priority keep the order they were in.
    private static func sort(_ boxes: inout [ArtworkColorBox], by priority: (ArtworkColorBox) -> Int) {
        boxes = boxes.enumerated()
            .map { (offset: $0.offset, priority: priority($0.element), box: $0.element) }
            .sorted { ($0.priority, $0.offset) < ($1.priority, $1.offset) }
            .map(\.box)
    }
}
