import CoreText
import HAIconic
import Testing
import UIKit

/// The bundled font: that it registers, and that it has a glyph for every icon the enum names.
struct IconFontTests {
    init() {
        MaterialDesignIcons.register()
    }

    @Test func theFontIsAvailableOnceRegistered() throws {
        let font = try #require(UIFont(name: MaterialDesignIcons.familyName, size: 24))
        #expect(font.fontName == MaterialDesignIcons.familyName)
        #expect(font.familyName.replacingOccurrences(of: " ", with: "") == MaterialDesignIcons.familyName)
    }

    @Test func registeringAgainChangesNothing() throws {
        MaterialDesignIcons.register()
        MaterialDesignIcons.register()
        let font = try #require(UIFont(name: MaterialDesignIcons.familyName, size: 24))
        #expect(font.fontName == MaterialDesignIcons.familyName)
    }

    @Test func theFontIsReturnedAtTheSizeAskedFor() {
        let font = MaterialDesignIcons.font(ofSize: 32)
        #expect(font.fontName == MaterialDesignIcons.familyName)
        #expect(font.pointSize == 32)
    }

    /// Zero would hand back the system font, so a size of zero is the default size instead.
    @Test func aSizeOfZeroIsTheDefaultSize() {
        let font = MaterialDesignIcons.font(ofSize: 0)
        #expect(font.fontName == MaterialDesignIcons.familyName)
        #expect(font.pointSize == 10)
    }

    @Test(arguments: [
        MaterialDesignIcons.lightbulbIcon, .thermometerIcon, .homeAssistantIcon, .weatherSunnyIcon,
        .powerPlugIcon, .doorOpenIcon, .lockIcon, .fanIcon, .zodiacVirgoIcon, .abTestingIcon,
    ])
    func aSampleOfIconsHaveAGlyph(icon: MaterialDesignIcons) {
        #expect(Self.glyph(for: icon) != 0)
    }

    /// Checks the whole enum against the font, so a font and an enum generated from different
    /// versions of Material Design Icons cannot ship together.
    @Test func everyIconHasAGlyph() {
        let missing = MaterialDesignIcons.allCases.filter { Self.glyph(for: $0) == 0 }
        #expect(missing.map(\.name).isEmpty)
    }

    @Test func aCharacterOutsideTheIconsHasNoGlyph() {
        let font = CTFontCreateWithName(MaterialDesignIcons.familyName as CFString, 24, nil)
        var characters = Array("\u{F0000}".utf16)
        var glyphs = [CGGlyph](repeating: 0, count: characters.count)
        let found = CTFontGetGlyphsForCharacters(font, &characters, &glyphs, characters.count)
        #expect(!found)
    }

    @Test func anIconIsAnAttributedStringInTheIconFont() throws {
        let string = MaterialDesignIcons.lightbulbIcon.attributedString(ofSize: 20, color: .red)
        #expect(string.string == MaterialDesignIcons.lightbulbIcon.unicode)
        let attributes = string.attributes(at: 0, effectiveRange: nil)
        let font = try #require(attributes[.font] as? UIFont)
        #expect(font.fontName == MaterialDesignIcons.familyName)
        #expect(font.pointSize == 20)
        #expect(attributes[.foregroundColor] as? UIColor == .red)
    }

    @Test func anIconWithoutAColourLeavesTheColourToTheText() {
        let string = MaterialDesignIcons.lightbulbIcon.attributedString(ofSize: 20, color: nil)
        #expect(string.attributes(at: 0, effectiveRange: nil)[.foregroundColor] == nil)
    }

    /// The insets become kerned spaces around the glyph and a baseline offset.
    @Test func edgeInsetsPadTheAttributedString() {
        let insets = UIEdgeInsets(top: 1, left: 3, bottom: 5, right: 7)
        let string = MaterialDesignIcons.lightbulbIcon.attributedString(ofSize: 20, color: nil, edgeInsets: insets)
        let characters = Array(string.string.unicodeScalars)
        #expect(characters.count == 3)
        #expect(characters.first == " " && characters.last == " ")
        #expect(string.attribute(.kern, at: 0, effectiveRange: nil) as? CGFloat == 3)
        #expect(string.attribute(.kern, at: string.length - 1, effectiveRange: nil) as? CGFloat == 7)
        #expect(string.attribute(.baselineOffset, at: 1, effectiveRange: nil) as? CGFloat == 4)
    }

    @Test func anIconIsDrawnAtTheSizeAskedFor() {
        let image = MaterialDesignIcons.lightbulbIcon.image(ofSize: CGSize(width: 36, height: 36), color: .white)
        #expect(image.size == CGSize(width: 36, height: 36))
        #expect(ImageInk.inkedPixels(of: image) > 0)
    }

    @Test func anIconIsDrawnInTheColourGiven() throws {
        let image = MaterialDesignIcons.squareIcon.image(ofSize: CGSize(width: 24, height: 24), color: .blue)
        let color = try #require(ImageInk.strongestColor(of: image))
        #expect(color.red < 5 && color.green < 5 && color.blue > 250)
    }

    /// Without the font every private-use character falls back to the same missing-character box.
    @Test func differentIconsDrawDifferently() {
        let size = CGSize(width: 36, height: 36)
        let lightbulb = MaterialDesignIcons.lightbulbIcon.image(ofSize: size, color: .black)
        let thermometer = MaterialDesignIcons.thermometerIcon.image(ofSize: size, color: .black)
        #expect(lightbulb.pngData() != thermometer.pngData())
    }

    @Test func edgeInsetsShrinkTheImage() {
        let insets = UIEdgeInsets(top: 2, left: 4, bottom: 6, right: 8)
        let image = MaterialDesignIcons.lightbulbIcon.image(
            ofSize: CGSize(width: 40, height: 40),
            color: .black,
            edgeInsets: insets
        )
        #expect(image.size == CGSize(width: 28, height: 32))
    }

    private static func glyph(for icon: MaterialDesignIcons) -> CGGlyph {
        let font = CTFontCreateWithName(MaterialDesignIcons.familyName as CFString, 24, nil)
        var characters = Array(icon.unicode.utf16)
        var glyphs = [CGGlyph](repeating: 0, count: characters.count)
        guard CTFontGetGlyphsForCharacters(font, &characters, &glyphs, characters.count) else { return 0 }
        return glyphs[0]
    }
}
