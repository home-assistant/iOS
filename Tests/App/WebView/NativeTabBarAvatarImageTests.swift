import Foundation
@testable import HomeAssistant
import Testing
import UIKit

struct NativeTabBarAvatarImageTests {
    private func solidPicture(_ color: UIColor, size: CGSize) -> UIImage {
        UIGraphicsImageRenderer(size: size).image { context in
            color.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
    }

    /// Red, green and blue at a point, 0 to 255.
    private func color(of image: UIImage, atX x: CGFloat, y: CGFloat) throws -> [UInt8] {
        let source = try #require(image.cgImage)
        let space = try #require(CGColorSpace(name: CGColorSpace.sRGB))
        var pixel = [UInt8](repeating: 0, count: 4)
        let context = try #require(CGContext(
            data: &pixel,
            width: 1,
            height: 1,
            bitsPerComponent: 8,
            bytesPerRow: 4,
            space: space,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.draw(source, in: CGRect(
            x: -x,
            y: y + 1 - image.size.height,
            width: image.size.width,
            height: image.size.height
        ))
        return Array(pixel.prefix(3))
    }

    @Test("The avatar is rendered at the requested size and keeps its own colours in a bar")
    func sizeAndRenderingMode() {
        let avatar = NativeTabBarAvatarImage.circular(nil, initial: "Bruno", size: 24)
        #expect(avatar.size == CGSize(width: 24, height: 24))
        #expect(avatar.renderingMode == .alwaysOriginal)
        #expect(avatar.cgImage != nil)
    }

    @Test("Without a picture the avatar shows the user's initial, so different users look different")
    func initialsFallback() {
        let bruno = NativeTabBarAvatarImage.circular(nil, initial: "bruno", size: 24)
        let ana = NativeTabBarAvatarImage.circular(nil, initial: "Ana", size: 24)
        let nobody = NativeTabBarAvatarImage.circular(nil, initial: "", size: 24)
        #expect(bruno.pngData() != ana.pngData())
        #expect(nobody.cgImage != nil)
    }

    /// A theme with a light primary colour has dark text for it; the initial is drawn in both.
    @Test("The initial and what it is on take the colours of the bar's theme")
    func initialTakesTheThemesColours() throws {
        let avatar = NativeTabBarAvatarImage.circular(
            nil,
            initial: "B",
            size: 24,
            tint: UIColor(red: 1, green: 0.6, blue: 0, alpha: 1),
            initialColor: .black
        )
        let plain = NativeTabBarAvatarImage.circular(nil, initial: "B", size: 24)
        #expect(avatar.pngData() != plain.pngData())
        let ring = try color(of: avatar, atX: 12, y: 3)
        #expect(ring == [255, 153, 0])
    }

    @Test("A picture is not tinted")
    func pictureIsNotTinted() {
        let picture = solidPicture(.red, size: CGSize(width: 50, height: 50))
        let plain = NativeTabBarAvatarImage.circular(picture, initial: "B", size: 24)
        let themed = NativeTabBarAvatarImage.circular(
            picture,
            initial: "B",
            size: 24,
            tint: .green,
            initialColor: .black
        )
        #expect(plain.pngData() == themed.pngData())
    }

    @Test("A picture fills the circle whatever its aspect ratio")
    func pictureFillsTheCircle() {
        let wide = solidPicture(.red, size: CGSize(width: 200, height: 50))
        let tall = solidPicture(.red, size: CGSize(width: 50, height: 200))
        let fromWide = NativeTabBarAvatarImage.circular(wide, initial: "B", size: 24)
        let fromTall = NativeTabBarAvatarImage.circular(tall, initial: "B", size: 24)
        let initials = NativeTabBarAvatarImage.circular(nil, initial: "B", size: 24)
        #expect(fromWide.size == CGSize(width: 24, height: 24))
        #expect(fromWide.pngData() == fromTall.pngData())
        #expect(fromWide.pngData() != initials.pngData())
    }
}
