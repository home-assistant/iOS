import CoreGraphics
import HAIconic
import Testing
import UIKit

/// The logos the frontend draws for `mdi:` names that Material Design Icons does not have.
struct BrandIconTests {
    @Test func everyLogoIsNamedAsTheAppNormalizesTheFrontendsName() {
        #expect(BrandIcon.allCases.map(\.rawValue) == ["music_assistant", "esphome", "matter", "mqtt"])
        #expect(BrandIcon(rawValue: "music_assistant") == .musicAssistant)
        #expect(BrandIcon(rawValue: "music-assistant") == nil)
        #expect(BrandIcon(rawValue: "mdi:esphome") == nil)
    }

    /// A logo only exists because the font has no icon by that name. If a later font added one, the
    /// frontend would still draw its own logo, but `MaterialDesignIcons(named:)` would stop falling back.
    @Test(arguments: BrandIcon.allCases)
    func noLogoSharesANameWithAnIcon(brand: BrandIcon) {
        #expect(MaterialDesignIcons(named: brand.rawValue, fallback: .emoticonSadIcon) == .emoticonSadIcon)
    }

    @Test(arguments: BrandIcon.allCases)
    func everyLogoIsAPathInsideTheIconBox(brand: BrandIcon) throws {
        let path = try #require(SVGPath.cgPath(from: brand.pathData))
        let box = CGRect(x: 0, y: 0, width: 24, height: 24)
        #expect(box.insetBy(dx: -0.5, dy: -0.5).contains(path.boundingBoxOfPath))
        #expect(path.boundingBoxOfPath.width > 12)
        #expect(path.boundingBoxOfPath.height > 12)
    }

    @Test(arguments: BrandIcon.allCases)
    func aLogoIsDrawnSquareAtTheShorterSide(brand: BrandIcon) {
        let image = brand.image(ofSize: CGSize(width: 48, height: 32), color: .red)
        #expect(image.size == CGSize(width: 32, height: 32))
        #expect(ImageInk.inkedPixels(of: image) > 0)
    }

    @Test func aLogoIsFilledWithTheColourGiven() throws {
        let red = try #require(ImageInk.strongestColor(of: BrandIcon.mqtt.image(
            ofSize: .init(width: 24, height: 24),
            color: .red
        )))
        #expect(red.red > 250 && red.green < 5 && red.blue < 5)
    }

    @Test func aLogoWithoutAColourIsBlack() throws {
        let color = try #require(ImageInk.strongestColor(of: BrandIcon.matter.image(
            ofSize: .init(width: 24, height: 24),
            color: nil
        )))
        #expect(color.red < 5 && color.green < 5 && color.blue < 5)
    }

    @Test(arguments: [CGSize.zero, CGSize(width: 0, height: 24), CGSize(width: -10, height: -10)])
    func anEmptySizeDrawsNothing(size: CGSize) {
        let image = BrandIcon.esphome.image(ofSize: size, color: .red)
        #expect(image.size == .zero)
        #expect(image.cgImage == nil)
    }

    @Test func differentLogosDrawDifferently() {
        let size = CGSize(width: 24, height: 24)
        let images = BrandIcon.allCases.map { $0.image(ofSize: size, color: .black).pngData() }
        #expect(Set(images).count == BrandIcon.allCases.count)
    }
}
