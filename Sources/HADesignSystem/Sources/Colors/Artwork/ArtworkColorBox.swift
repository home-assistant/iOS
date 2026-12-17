import Foundation

/// A box of the colour space holding some of a picture's colours: `@vibrant/quantizer-mmcq`'s
/// `VBox`. Splitting boxes at their median until there are enough of them is how a picture is
/// reduced to a few colours.
struct ArtworkColorBox {
    private enum Channel {
        case red, green, blue
    }

    private(set) var red: ClosedRange<Int>
    private(set) var green: ClosedRange<Int>
    private(set) var blue: ClosedRange<Int>
    private let histogram: ArtworkColorHistogram

    /// The box around every colour of a picture.
    init(histogram: ArtworkColorHistogram) {
        self.histogram = histogram
        self.red = histogram.redRange
        self.green = histogram.greenRange
        self.blue = histogram.blueRange
    }

    var volume: Int {
        red.count * green.count * blue.count
    }

    /// How many of the picture's pixels are in the box.
    var count: Int {
        var total = 0
        for red in red {
            for green in green {
                for blue in blue {
                    total += histogram.count(red: red, green: green, blue: blue)
                }
            }
        }
        return total
    }

    /// The average colour of the pixels in the box.
    var average: ArtworkSwatch {
        let multiplier = Double(1 << ArtworkColorHistogram.shift)
        var total = 0
        var sums = (red: 0.0, green: 0.0, blue: 0.0)
        for red in red {
            for green in green {
                for blue in blue {
                    let count = histogram.count(red: red, green: green, blue: blue)
                    guard count > 0 else {
                        continue
                    }
                    total += count
                    sums.red += Double(count) * (Double(red) + 0.5) * multiplier
                    sums.green += Double(count) * (Double(green) + 0.5) * multiplier
                    sums.blue += Double(count) * (Double(blue) + 0.5) * multiplier
                }
            }
        }
        guard total > 0 else {
            // An empty box is the colour at its middle.
            return ArtworkSwatch(
                red: Int(multiplier * Double(red.lowerBound + red.upperBound + 1) / 2),
                green: Int(multiplier * Double(green.lowerBound + green.upperBound + 1) / 2),
                blue: Int(multiplier * Double(blue.lowerBound + blue.upperBound + 1) / 2),
                population: 0
            )
        }
        return ArtworkSwatch(
            red: Int(sums.red / Double(total)),
            green: Int(sums.green / Double(total)),
            blue: Int(sums.blue / Double(total)),
            population: total
        )
    }

    /// The box cut in two along its longest side, near the median of its pixels. One box when it
    /// holds a single pixel, none when it holds nothing.
    func split() -> [ArtworkColorBox] {
        let count = count
        guard count > 0 else {
            return []
        }
        guard count > 1 else {
            return [self]
        }
        let longest = max(red.count, green.count, blue.count)
        let channel: Channel = longest == red.count ? .red : longest == green.count ? .green : .blue
        let range = range(of: channel)

        // How many pixels there are up to and including each position along the channel.
        var accumulated = [Int](repeating: 0, count: range.upperBound + 1)
        var total = 0
        for position in range {
            total += slice(of: channel, at: position)
            accumulated[position] = total
        }
        var splitPoint = -1
        var remaining = [Int](repeating: 0, count: accumulated.count)
        for (position, sum) in accumulated.enumerated() where sum != 0 {
            if splitPoint < 0, Double(sum) > Double(total) / 2 {
                splitPoint = position
            }
            remaining[position] = total - sum
        }

        let left = splitPoint - range.lowerBound
        let right = range.upperBound - splitPoint
        var cut: Int
        if left <= right {
            cut = max(0, min(range.upperBound - 1, Int(Double(splitPoint) + Double(right) / 2)))
        } else {
            cut = min(range.upperBound, max(range.lowerBound, Int(Double(splitPoint) - 1 - Double(left) / 2)))
        }
        // The cut moves to where there are pixels on both sides of it.
        while cut < accumulated.count, accumulated[cut] == 0 {
            cut += 1
        }
        guard cut < accumulated.count else {
            return [self]
        }
        var after = remaining[cut]
        while after == 0, cut > 0, accumulated[cut - 1] != 0 {
            cut -= 1
            after = remaining[cut]
        }

        var first = self
        var second = self
        first.setRange(range.lowerBound ... max(cut, range.lowerBound), of: channel)
        guard cut + 1 <= range.upperBound else {
            return [first]
        }
        second.setRange(cut + 1 ... range.upperBound, of: channel)
        return [first, second]
    }

    private func range(of channel: Channel) -> ClosedRange<Int> {
        switch channel {
        case .red: red
        case .green: green
        case .blue: blue
        }
    }

    private mutating func setRange(_ range: ClosedRange<Int>, of channel: Channel) {
        switch channel {
        case .red: red = range
        case .green: green = range
        case .blue: blue = range
        }
    }

    /// How many pixels are in the slice of the box at one position along a channel.
    private func slice(of channel: Channel, at position: Int) -> Int {
        var total = 0
        switch channel {
        case .red:
            for green in green {
                for blue in blue {
                    total += histogram.count(red: position, green: green, blue: blue)
                }
            }
        case .green:
            for red in red {
                for blue in blue {
                    total += histogram.count(red: red, green: position, blue: blue)
                }
            }
        case .blue:
            for red in red {
                for green in green {
                    total += histogram.count(red: red, green: green, blue: position)
                }
            }
        }
        return total
    }
}
