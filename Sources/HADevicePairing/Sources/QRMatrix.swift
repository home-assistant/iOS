import Foundation

/// The squares of a QR code, for watchOS, which has no Core Image to make one.
///
/// It writes bytes at the lowest error correction, on a screen nothing covers, in versions 1 to 6. Those
/// hold up to 134 bytes, and the link of a ``WatchPairingOffer`` is always 130.
public struct QRMatrix: Equatable, Sendable {
    /// How many squares a side has, without the quiet zone around it.
    public let size: Int
    private var dark: [Bool]
    /// The squares that are not data: a mask leaves them alone.
    private var isFunction: [Bool]

    public subscript(row: Int, column: Int) -> Bool {
        dark[row * size + column]
    }

    /// Version, from the smallest: data bytes, error correction bytes a block, and blocks.
    private static let versions = [(19, 7, 1), (34, 10, 1), (55, 15, 1), (80, 20, 1), (108, 26, 1), (136, 18, 2)]

    /// `nil` when the text does not fit.
    public init?(_ text: String) {
        let bytes = Array(text.utf8)
        // Four bits say the data is bytes, and eight how many.
        guard let index = Self.versions.firstIndex(where: { bytes.count + 2 <= $0.0 }) else {
            return nil
        }
        let (dataCount, correctionCount, blockCount) = Self.versions[index]
        self.size = 21 + 4 * index
        self.dark = Array(repeating: false, count: size * size)
        self.isFunction = Array(repeating: false, count: size * size)
        drawFunctionPatterns(version: index + 1)
        draw(Self.codewords(
            of: bytes,
            dataCount: dataCount,
            correctionCount: correctionCount,
            blockCount: blockCount
        ))
        let candidates = (0 ..< 8).map { masked(with: $0) }
        if let best = candidates.min(by: { $0.penalty < $1.penalty }) {
            self.dark = best.dark
        }
    }

    // MARK: - Data

    private static func codewords(
        of bytes: [UInt8],
        dataCount: Int,
        correctionCount: Int,
        blockCount: Int
    ) -> [UInt8] {
        // The mode and the length are 4 and 8 bits, so every byte that follows is split over two.
        let length = UInt8(bytes.count)
        var data = [0x40 | length >> 4]
        var carry = length << 4
        for byte in bytes {
            data.append(carry | byte >> 4)
            carry = byte << 4
        }
        data.append(carry)
        var padding: UInt8 = 0xEC
        while data.count < dataCount {
            data.append(padding)
            padding ^= 0xEC ^ 0x11
        }
        let blockLength = dataCount / blockCount
        let blocks = (0 ..< blockCount).map { Array(data[$0 * blockLength ..< ($0 + 1) * blockLength]) }
        let corrections = blocks.map { correction(of: $0, count: correctionCount) }
        return (0 ..< blockLength).flatMap { index in blocks.map { $0[index] } }
            + (0 ..< correctionCount).flatMap { index in corrections.map { $0[index] } }
    }

    /// The Reed-Solomon remainder of a block.
    private static func correction(of block: [UInt8], count: Int) -> [UInt8] {
        var divisor = [UInt8](repeating: 0, count: count)
        divisor[count - 1] = 1
        var root: UInt8 = 1
        for _ in 0 ..< count {
            for index in 0 ..< count {
                divisor[index] = multiply(divisor[index], root)
                if index + 1 < count {
                    divisor[index] ^= divisor[index + 1]
                }
            }
            root = multiply(root, 2)
        }
        var remainder = [UInt8](repeating: 0, count: count)
        for byte in block {
            let factor = byte ^ remainder.removeFirst()
            remainder.append(0)
            for index in 0 ..< count {
                remainder[index] ^= multiply(divisor[index], factor)
            }
        }
        return remainder
    }

    /// In the field of 256 elements QR codes calculate in.
    private static func multiply(_ left: UInt8, _ right: UInt8) -> UInt8 {
        var product = 0
        for bit in (0 ..< 8).reversed() {
            product = (product << 1) ^ ((product >> 7) * 0x11D)
            product ^= ((Int(right) >> bit) & 1) * Int(left)
        }
        return UInt8(product)
    }

    // MARK: - Drawing

    private mutating func setFunction(_ row: Int, _ column: Int, _ isDark: Bool) {
        dark[row * size + column] = isDark
        isFunction[row * size + column] = true
    }

    private mutating func drawFunctionPatterns(version: Int) {
        for index in 0 ..< size {
            setFunction(6, index, index.isMultiple(of: 2))
            setFunction(index, 6, index.isMultiple(of: 2))
        }
        for (row, column) in [(3, 3), (3, size - 4), (size - 4, 3)] {
            for rowOffset in -4 ... 4 {
                for columnOffset in -4 ... 4 {
                    let (row, column) = (row + rowOffset, column + columnOffset)
                    guard (0 ..< size).contains(row), (0 ..< size).contains(column) else { continue }
                    let ring = max(abs(rowOffset), abs(columnOffset))
                    setFunction(row, column, ring != 2 && ring != 4)
                }
            }
        }
        if version > 1 {
            let center = size - 7
            for rowOffset in -2 ... 2 {
                for columnOffset in -2 ... 2 {
                    setFunction(
                        center + rowOffset,
                        center + columnOffset,
                        max(abs(rowOffset), abs(columnOffset)) != 1
                    )
                }
            }
        }
        // Keeps its place until the mask is known.
        drawFormat(mask: 0)
    }

    /// Which error correction and mask were used, written twice.
    private mutating func drawFormat(mask: Int) {
        // 01 is the lowest error correction.
        let data = 1 << 3 | mask
        var remainder = data
        for _ in 0 ..< 10 {
            remainder = (remainder << 1) ^ ((remainder >> 9) * 0x537)
        }
        let bits = (data << 10 | remainder) ^ 0x5412
        func bit(_ index: Int) -> Bool { (bits >> index) & 1 == 1 }
        for index in 0 ... 5 {
            setFunction(index, 8, bit(index))
        }
        setFunction(7, 8, bit(6))
        setFunction(8, 8, bit(7))
        setFunction(8, 7, bit(8))
        for index in 9 ..< 15 {
            setFunction(8, 14 - index, bit(index))
        }
        for index in 0 ..< 8 {
            setFunction(8, size - 1 - index, bit(index))
        }
        for index in 8 ..< 15 {
            setFunction(size - 15 + index, 8, bit(index))
        }
        setFunction(size - 8, 8, true)
    }

    /// In columns of two, from the bottom right, up and down in turn.
    private mutating func draw(_ codewords: [UInt8]) {
        var index = 0
        var right = size - 1
        while right >= 1 {
            // The column of the timing pattern is skipped.
            if right == 6 {
                right = 5
            }
            let isUpward = (right + 1) & 2 == 0
            for step in 0 ..< size {
                let row = isUpward ? size - 1 - step : step
                for column in [right, right - 1] where !isFunction[row * size + column] {
                    guard index < codewords.count * 8 else { continue }
                    dark[row * size + column] = (codewords[index >> 3] >> (7 - index & 7)) & 1 == 1
                    index += 1
                }
            }
            right -= 2
        }
    }

    // MARK: - Mask

    private func masked(with mask: Int) -> QRMatrix {
        var matrix = self
        for row in 0 ..< size {
            for column in 0 ..< size where !isFunction[row * size + column] {
                if Self.inverts(row, column, mask: mask) {
                    matrix.dark[row * size + column].toggle()
                }
            }
        }
        matrix.drawFormat(mask: mask)
        return matrix
    }

    private static func inverts(_ row: Int, _ column: Int, mask: Int) -> Bool {
        switch mask {
        case 0: return (row + column).isMultiple(of: 2)
        case 1: return row.isMultiple(of: 2)
        case 2: return column.isMultiple(of: 3)
        case 3: return (row + column).isMultiple(of: 3)
        case 4: return (row / 2 + column / 3).isMultiple(of: 2)
        case 5: return row * column % 2 + row * column % 3 == 0
        case 6: return (row * column % 2 + row * column % 3).isMultiple(of: 2)
        default: return ((row + column) % 2 + row * column % 3).isMultiple(of: 2)
        }
    }

    /// How hard the code is to read: long runs, blocks of one color, and too much of either.
    private var penalty: Int {
        var penalty = 0
        for line in 0 ..< size {
            for isRow in [true, false] {
                var run = 0
                var previous: Bool?
                for index in 0 ..< size {
                    let square = isRow ? self[line, index] : self[index, line]
                    run = square == previous ? run + 1 : 1
                    previous = square
                    penalty += run == 5 ? 3 : run > 5 ? 1 : 0
                }
            }
        }
        for row in 0 ..< size - 1 {
            for column in 0 ..< size - 1 {
                let square = self[row, column]
                if square == self[row, column + 1], square == self[row + 1, column],
                   square == self[row + 1, column + 1] {
                    penalty += 3
                }
            }
        }
        let darkCount = dark.filter { $0 }.count
        return penalty + abs(darkCount * 20 - size * size * 10) / (size * size) * 10
    }
}
