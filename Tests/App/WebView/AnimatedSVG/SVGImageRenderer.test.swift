import Foundation
@testable import HomeAssistant
import Testing
import UIKit

/// An SVG that stands still, drawn as a picture: what a notification's QR code needs.
struct SVGImageRendererTests {
    /// A pairing code as Home Assistant writes it (`pyqrcode`): a white square, and the modules as
    /// lines one module thick in a group scaled to the module's size. Here one module, the fifth of
    /// nine in each direction.
    private static let pairingCode = """
    <?xml version="1.0" encoding="UTF-8"?>
    <svg xmlns="http://www.w3.org/2000/svg" height="45" width="45" class="pyqrcode">\
    <path fill="#FFF" d="M0 0h45v45h-45z"/>\
    <path transform="scale(5)" stroke="#000" class="pyqrline" d="M4 4.5h1"/></svg>
    """

    private func image(_ svg: String, scale: CGFloat = 1) -> UIImage? {
        SVGImageRenderer.image(from: Data(svg.utf8), scale: scale)
    }

    /// The colour of one pixel, as its red, green, blue and alpha from 0 to 255.
    private func pixel(_ image: UIImage, x: Int, y: Int) throws -> [UInt8] {
        let cgImage = try #require(image.cgImage)
        var bytes = [UInt8](repeating: 0, count: 4)
        let context = try #require(CGContext(
            data: &bytes,
            width: 1,
            height: 1,
            bitsPerComponent: 8,
            bytesPerRow: 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        // The context's origin is at the bottom, the picture's at the top.
        context.draw(cgImage, in: CGRect(
            x: -CGFloat(x),
            y: CGFloat(y) - CGFloat(cgImage.height) + 1,
            width: CGFloat(cgImage.width),
            height: CGFloat(cgImage.height)
        ))
        return bytes
    }

    @Test func aPairingCodeIsDrawnAtTheSizeItAsksFor() throws {
        let image = try #require(image(Self.pairingCode))

        #expect(image.size == CGSize(width: 45, height: 45))
        try #expect(pixel(image, x: 22, y: 22) == [0, 0, 0, 255])
        try #expect(pixel(image, x: 10, y: 10) == [255, 255, 255, 255])
        try #expect(pixel(image, x: 27, y: 22) == [255, 255, 255, 255])
        try #expect(pixel(image, x: 22, y: 27) == [255, 255, 255, 255])
    }

    @Test func itIsDrawnSharpForTheScreen() throws {
        let image = try #require(image(Self.pairingCode, scale: 3))

        #expect(image.size == CGSize(width: 45, height: 45))
        #expect(image.cgImage?.width == 135)
    }

    @Test(arguments: [
        (
            #"<svg width="4000" height="2000"><rect width="4000" height="2000"/></svg>"#,
            CGSize(width: 4000, height: 2000)
        ),
        // More than the limit in points too: less than a pixel a point.
        (
            #"<svg width="10000" height="10000"><rect width="10" height="10"/></svg>"#,
            CGSize(width: 10000, height: 10000)
        ),
    ])
    func aPictureIsNeverDrawnLargerThanTheLimit(svg: String, size: CGSize) throws {
        let image = try #require(image(svg, scale: 3))

        #expect(image.size == size)
        #expect(CGFloat(image.cgImage?.width ?? 0) <= SVGImageRenderer.maximumPixelSide)
        #expect(CGFloat(image.cgImage?.height ?? 0) <= SVGImageRenderer.maximumPixelSide)
        #expect(CGFloat(image.cgImage?.width ?? 0) > SVGImageRenderer.maximumPixelSide - 2)
    }

    /// A view box fitted whole and centred is the only way one is drawn: said so or not.
    @Test(arguments: ["xMidYMid", "xMidYMid meet"])
    func theDefaultFitMayBeWrittenOut(preserveAspectRatio: String) {
        let svg = """
        <svg width="40" height="20" viewBox="0 0 10 10" preserveAspectRatio="\(preserveAspectRatio)">\
        <rect width="10" height="10"/></svg>
        """
        #expect(image(svg)?.size == CGSize(width: 40, height: 20))
    }

    /// Without a width and a height the picture is as large as its view box, which is fitted into
    /// a size of another shape and centred.
    @Test func theViewBoxIsFittedIntoThePicture() throws {
        let boxed =
            try #require(image(#"<svg viewBox="10 10 20 20"><rect x="10" y="10" width="20" height="20"/></svg>"#))
        #expect(boxed.size == CGSize(width: 20, height: 20))
        try #expect(pixel(boxed, x: 1, y: 1) == [0, 0, 0, 255])

        let wide = try #require(image(
            ##"<svg width="40" height="20" viewBox="0 0 10 10"><rect width="10" height="10" fill="#f00"/></svg>"##
        ))
        #expect(wide.size == CGSize(width: 40, height: 20))
        try #expect(pixel(wide, x: 20, y: 10) == [255, 0, 0, 255])
        try #expect(pixel(wide, x: 5, y: 10) == [0, 0, 0, 0])
        try #expect(pixel(wide, x: 35, y: 10) == [0, 0, 0, 0])
    }

    @Test func aGroupIsAsOpaqueAsItSaysWhateverItsShapesOverlap() throws {
        let image = try #require(image("""
        <svg width="10" height="10"><g opacity="0.5">\
        <rect width="10" height="10" fill="#fff"/><rect width="10" height="10" fill="#fff"/></g></svg>
        """))

        let alpha = try pixel(image, x: 5, y: 5)[3]
        #expect((126 ... 129).contains(alpha))
    }

    @Test func strokesAreDrawnAsTheyAreStyled() throws {
        let image = try #require(image("""
        <svg width="20" height="20"><path d="M2 10h16" stroke="#00f" stroke-width="4" \
        stroke-linecap="round" stroke-linejoin="bevel" stroke-dasharray="4 4" fill="none"/></svg>
        """))

        try #expect(pixel(image, x: 3, y: 10) == [0, 0, 255, 255])
        try #expect(pixel(image, x: 8, y: 10)[3] < 255)
        try #expect(pixel(image, x: 3, y: 3) == [0, 0, 0, 0])
    }

    /// What a still picture drawn here would get wrong gives no picture, and the text takes its place.
    @Test(arguments: [
        "not an svg",
        #"<svg width="10" height="10"><text>Hello</text></svg>"#,
        #"<svg width="10" height="10"><clipPath id="c"><rect width="5" height="5"/></clipPath><rect width="10" height="10" clip-path="url(#c)"/></svg>"#,
        #"<svg width="10" height="10"><style>#a {animation: s 1s} @keyframes s {0% {opacity: 0} 100% {opacity: 1}}</style><rect id="a" width="10" height="10"/></svg>"#,
        #"<svg width="0.5" height="0.5"><rect width="1" height="1"/></svg>"#,
        #"<svg width="40" height="20" viewBox="0 0 10 10" preserveAspectRatio="none"><rect width="10" height="10"/></svg>"#,
        #"<svg width="40" height="20" viewBox="0 0 10 10" preserveAspectRatio="xMidYMid slice"><rect width="10" height="10"/></svg>"#,
        #"<svg width="40" height="20" viewBox="0 0 10 10" preserveAspectRatio="xMinYMin meet"><rect width="10" height="10"/></svg>"#,
    ])
    func whatCannotBeDrawnExactlyGivesNoPicture(svg: String) {
        #expect(image(svg) == nil)
    }

    @Test func aFileTooLargeIsNotRead() {
        let padding = String(repeating: " ", count: SVGImageRenderer.maximumDataSize)
        #expect(image(#"<svg width="10" height="10">\#(padding)<rect width="10" height="10"/></svg>"#) == nil)
    }
}
