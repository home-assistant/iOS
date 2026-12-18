#if os(iOS)
import HAIconic
import Testing
import UIKit

/// The icon a settings row shows: 24 points square, tinted by the row, a little smaller on the Mac.
struct IconDrawableSettingsTests {
    init() {
        MaterialDesignIcons.register()
    }

    @Test func aSettingsIconIs24PointsSquare() {
        #expect(MaterialDesignIcons.settingsIconSize == CGSize(width: 24, height: 24))
        let image = MaterialDesignIcons.cogIcon.settingsIcon(for: UITraitCollection(userInterfaceIdiom: .phone))
        #expect(image.size == CGSize(width: 24, height: 24))
    }

    @Test(arguments: [UIUserInterfaceIdiom.phone, .pad, .mac])
    func aSettingsIconTakesTheRowsTint(idiom: UIUserInterfaceIdiom) {
        let image = MaterialDesignIcons.cogIcon.settingsIcon(for: UITraitCollection(userInterfaceIdiom: idiom))
        #expect(image.renderingMode == .alwaysTemplate)
        #expect(ImageInk.inkedPixels(of: image) > 0)
    }

    /// The Mac draws the glyph two points in from every edge, which leaves fewer pixels inked.
    @Test func onTheMacTheGlyphIsInset() {
        let phone = MaterialDesignIcons.squareIcon.settingsIcon(for: UITraitCollection(userInterfaceIdiom: .phone))
        let pad = MaterialDesignIcons.squareIcon.settingsIcon(for: UITraitCollection(userInterfaceIdiom: .pad))
        let mac = MaterialDesignIcons.squareIcon.settingsIcon(for: UITraitCollection(userInterfaceIdiom: .mac))
        #expect(mac.size == phone.size)
        #expect(ImageInk.inkedPixels(of: mac) < ImageInk.inkedPixels(of: phone))
        #expect(ImageInk.inkedPixels(of: pad) == ImageInk.inkedPixels(of: phone))
    }
}
#endif
