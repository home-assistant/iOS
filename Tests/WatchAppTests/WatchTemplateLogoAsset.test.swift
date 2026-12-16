import CoreGraphics
import Foundation
import Testing
import UIKit

struct WatchTemplateLogoAssetTests {
    private static let imageSetURL = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .appendingPathComponent("Sources/WatchWidgets/Assets.xcassets/TemplateLogo.imageset")

    @Test func isATemplateWithTheTreeCutOutOfTheHouse() throws {
        let data = try Data(contentsOf: Self.imageSetURL.appendingPathComponent("Contents.json"))
        let contents = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        let properties = try #require(contents["properties"] as? [String: Any])
        #expect(properties["template-rendering-intent"] as? String == "template")

        let alpha = try AlphaMap(contentsOf: Self.imageSetURL.appendingPathComponent("ha-logo-watch.png"))
        let treeTopNode = alpha.value(atX: 0.50, y: 0.35)
        let houseLeftWall = alpha.value(atX: 0.23, y: 0.47)
        let houseRightWall = alpha.value(atX: 0.77, y: 0.47)
        #expect(treeTopNode < 0.1)
        #expect(houseLeftWall > 0.9)
        #expect(houseRightWall > 0.9)
    }

    @Test func keepsTheLogoMarginForTheRoundCornerMask() throws {
        let alpha = try AlphaMap(contentsOf: Self.imageSetURL.appendingPathComponent("ha-logo-watch.png"))
        #expect(alpha.width == alpha.height)
        #expect(alpha.maxValue(inBorderFraction: 0.1) == 0)
    }

    private struct AlphaMap {
        let width: Int
        let height: Int
        private let bytes: [UInt8]

        init(contentsOf url: URL) throws {
            let image = try #require(UIImage(contentsOfFile: url.path)?.cgImage)
            self.width = image.width
            self.height = image.height
            var buffer = [UInt8](repeating: 0, count: width * height * 4)
            let drawn = buffer.withUnsafeMutableBytes { raw -> Bool in
                guard let context = CGContext(
                    data: raw.baseAddress,
                    width: image.width,
                    height: image.height,
                    bitsPerComponent: 8,
                    bytesPerRow: image.width * 4,
                    space: CGColorSpaceCreateDeviceRGB(),
                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
                ) else { return false }
                context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
                return true
            }
            try #require(drawn)
            self.bytes = buffer
        }

        func value(atX x: Double, y: Double) -> Double {
            let column = min(Int(x * Double(width)), width - 1)
            let row = min(Int(y * Double(height)), height - 1)
            return Double(bytes[(row * width + column) * 4 + 3]) / 255
        }

        func maxValue(inBorderFraction fraction: Double) -> UInt8 {
            let insetX = Int(Double(width) * fraction)
            let insetY = Int(Double(height) * fraction)
            var maximum: UInt8 = 0
            for row in 0 ..< height {
                for column in 0 ..< width
                    where row < insetY || row >= height - insetY || column < insetX || column >= width - insetX {
                    maximum = max(maximum, bytes[(row * width + column) * 4 + 3])
                }
            }
            return maximum
        }
    }
}
