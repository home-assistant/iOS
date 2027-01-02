import CoreGraphics
@testable import HomeAssistant
import SwiftUI
import Testing
import UIKit
import WidgetKit

struct WidgetPictureElementsRendererTests {
    private static func png(_ color: UIColor, width: CGFloat, height: CGFloat) -> Data {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: .init(width: width, height: height), format: format).pngData { context in
            color.setFill()
            context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        }
    }

    private static func color(of image: UIImage, at point: CGPoint) -> [UInt8]? {
        guard let source = image.cgImage else { return nil }
        var pixel = [UInt8](repeating: 0, count: 4)
        let context = CGContext(
            data: &pixel, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        )
        context?.draw(source, in: CGRect(
            x: -point.x, y: point.y - CGFloat(source.height) + 1,
            width: CGFloat(source.width), height: CGFloat(source.height)
        ))
        return Array(pixel.prefix(3))
    }

    @available(iOS 17, *)
    private static func entry(state: String, size: CGSize) async -> WidgetPictureElementsEntry {
        await WidgetPictureElementsTimelineProvider.entry(
            card: nil,
            layout: .init(
                imagePath: "plan",
                layers: [.init(
                    entityId: "light.kitchen", imagePaths: ["on": "lit"], defaultImagePath: nil,
                    position: .init(x: 0.25, y: 0.5), anchor: .init(x: 0.5, y: 0.5), width: 0.5, blendMode: nil
                )],
                controls: [
                    .init(id: "1", entityId: "light.kitchen", position: .zero, action: .toggle),
                    .init(id: "2", entityId: "climate.kitchen", position: .zero, action: .openEntity),
                ]
            ),
            states: ["light.kitchen": .init(
                value: state, domainState: nil, rawState: state,
                deviceClass: nil, liveColorHex: nil, groupMemberDomain: nil
            )],
            size: size,
            scale: 1
        ) { path in
            path == "plan" ? png(.blue, width: 200, height: 100) : png(.red, width: 100, height: 100)
        }
    }

    @available(iOS 17, *)
    @Test func aLayerIsDrawnOnlyInItsState() async throws {
        let size = CGSize(width: 200, height: 100)
        let lit = try await #require(Self.entry(state: "on", size: size).picture)
        #expect(Self.color(of: lit, at: .init(x: 50, y: 50)) == [255, 0, 0])
        #expect(Self.color(of: lit, at: .init(x: 150, y: 50)) == [0, 0, 255])
        let dark = try await #require(Self.entry(state: "off", size: size).picture)
        #expect(Self.color(of: dark, at: .init(x: 50, y: 50)) == [0, 0, 255])
    }

    @available(iOS 17, *)
    @Test func thePictureFillsTheWidthOfATallWidget() async throws {
        let entry = await Self.entry(state: "on", size: CGSize(width: 100, height: 200))
        let picture = try #require(entry.picture)
        #expect(picture.size == CGSize(width: 100, height: 50))
        #expect(Self.color(of: picture, at: .init(x: 25, y: 25)) == [255, 0, 0])
        #expect(Self.color(of: picture, at: .init(x: 75, y: 25)) == [0, 0, 255])
    }

    @available(iOS 17, *)
    @Test func everyControlOfTheCardIsShown() async {
        let entry = await Self.entry(state: "on", size: CGSize(width: 200, height: 100))
        #expect(entry.controls.map(\.entityId) == ["light.kitchen", "climate.kitchen"])
    }

    @available(iOS 17, *)
    @Test func aBackgroundThatCannotBeReadLeavesNoPicture() async {
        let card = WidgetPictureElementsCardReference(
            serverId: "server",
            dashboardPath: "lovelace",
            picture: "/local/plan.png"
        )
        let entry = await WidgetPictureElementsTimelineProvider.entry(
            card: card,
            layout: .init(imagePath: "plan", layers: [], controls: []),
            states: [:],
            size: CGSize(width: 200, height: 100),
            scale: 1
        ) { _ in Data("not a picture".utf8) }
        #expect(entry.picture == nil)
        #expect(entry.card == card)
    }

    private static func components(_ color: UIColor) -> [Int] {
        var (red, green, blue, alpha): (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0)
        color.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return [red, green, blue, alpha].map { Int(($0 * 255).rounded()) }
    }

    @Test func theEdgeColorsAreTheAveragesOfTheEdges() throws {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        // Red on the left half, blue on the right, and a green line along the bottom.
        let size = CGSize(width: 200, height: 100)
        let picture = UIGraphicsImageRenderer(size: size, format: format).image { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 100, height: 100))
            UIColor.blue.setFill()
            context.fill(CGRect(x: 100, y: 0, width: 100, height: 100))
            UIColor.green.setFill()
            context.fill(CGRect(x: 0, y: 98, width: 200, height: 2))
        }
        let colors = try #require(WidgetPictureElementsRenderer.edgeColors(of: picture))
        #expect(Self.components(colors.top) == [128, 0, 128, 255])
        #expect(Self.components(colors.bottom) == [0, 255, 0, 255])
        // 2 of the 100 rows of each side are the green line.
        #expect(Self.components(colors.left) == [250, 5, 0, 255])
        #expect(Self.components(colors.right) == [0, 5, 250, 255])

        // A picture that is see-through at an edge has no color to go on with there.
        let clear = UIGraphicsImageRenderer(size: size, format: format).image { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 50, width: 200, height: 50))
        }
        let clearColors = try #require(WidgetPictureElementsRenderer.edgeColors(of: clear))
        #expect(Self.components(clearColors.top) == [0, 0, 0, 0])
        #expect(Self.components(clearColors.bottom) == [255, 0, 0, 255])
        #expect(Self.components(clearColors.left) == [255, 0, 0, 128])

        #expect(WidgetPictureElementsRenderer.edgeColors(of: UIImage()) == nil)
    }

    @available(iOS 17, *)
    @Test func theEntryHasTheEdgeColorsOfItsPicture() async throws {
        let entry = await Self.entry(state: "off", size: CGSize(width: 200, height: 100))
        let colors = try #require(entry.edgeColors)
        #expect(Self.components(colors.top) == [0, 0, 255, 255])
        #expect(entry.background == .picture)
    }

    @Test func theBackgroundIsBlackUnlessItIsWhite() {
        #expect(WidgetPictureElementsBackground.picture.color == .black)
        #expect(WidgetPictureElementsBackground.black.color == .black)
        #expect(WidgetPictureElementsBackground.white.color == .white)
        #expect(WidgetPictureElementsBackground.caseDisplayRepresentations.count == 3)
    }

    @Test func theSizeOfAPictureIsReadWithoutDecodingIt() {
        #expect(
            WidgetPictureElementsRenderer.pixelSize(of: Self.png(.blue, width: 200, height: 100))
                == CGSize(width: 200, height: 100)
        )
        #expect(WidgetPictureElementsRenderer.pixelSize(of: Data("not a picture".utf8)) == nil)
    }

    /// A widget that is much higher than its picture must not decode the picture at that height.
    @available(iOS 17, *)
    @Test func aPictureIsDecodedAtTheSizeItIsShownAt() async throws {
        let entry = await WidgetPictureElementsTimelineProvider.entry(
            card: nil,
            layout: .init(imagePath: "plan", layers: [], controls: []),
            states: [:],
            size: CGSize(width: 100, height: 600),
            scale: 2
        ) { _ in Self.png(.blue, width: 2000, height: 1000) }
        let picture = try #require(entry.picture?.cgImage)
        #expect(picture.width == 200)
        #expect(picture.height == 100)
    }

    /// A picture that covers a large widget is drawn with no more pixels than the extension has
    /// the memory for.
    @available(iOS 17, *)
    @Test func aLargePictureIsDrawnWithFewerPixels() async throws {
        #expect(WidgetPictureElementsRenderer.scale(for: .init(width: 372, height: 140), displayScale: 3) == 3)
        #expect(
            WidgetPictureElementsRenderer
                .scale(for: .init(width: 500, height: 500), displayScale: 3) == 1.7320508075688772
        )
        let entry = await WidgetPictureElementsTimelineProvider.entry(
            card: nil,
            layout: .init(imagePath: "plan", layers: [], controls: []),
            states: [:],
            size: CGSize(width: 500, height: 500),
            scale: 3
        ) { _ in Self.png(.blue, width: 2000, height: 2000) }
        let picture = try #require(entry.picture)
        // It still fills the widget, to the pixel of its own that is nearest.
        #expect(abs(picture.size.width - 500) < 1)
        #expect(abs(picture.size.height - 500) < 1)
        let pixelCount = try CGFloat(#require(picture.cgImage).width * #require(picture.cgImage).height)
        #expect(pixelCount <= WidgetPictureElementsRenderer.maximumPixelCount * 1.01)
        #expect(pixelCount >= WidgetPictureElementsRenderer.maximumPixelCount * 0.99)
    }

    /// Decoding a large original whole is enough to have iOS end the widget extension.
    @Test func aLargeOriginalIsReadSmaller() throws {
        #expect(WidgetPictureElementsRenderer.subsampleFactor(for: .init(width: 1000, height: 1000)) == 1)
        #expect(WidgetPictureElementsRenderer.subsampleFactor(for: .init(width: 2480, height: 951)) == 2)
        #expect(WidgetPictureElementsRenderer.subsampleFactor(for: .init(width: 4000, height: 2000)) == 4)
        #expect(WidgetPictureElementsRenderer.subsampleFactor(for: .init(width: 20000, height: 20000)) == 8)

        // Asked for at its full size, it comes at the largest size that is read from few enough pixels.
        let large = try #require(
            WidgetPictureElementsRenderer.decode(Self.png(.blue, width: 4000, height: 2000), maximumPixelSize: 4000)
        )
        #expect(large.width == 1000)
        #expect(large.height == 500)
        // A small one is not touched.
        let small = try #require(
            WidgetPictureElementsRenderer.decode(Self.png(.blue, width: 400, height: 200), maximumPixelSize: 400)
        )
        #expect(small.width == 400)
        #expect(small.height == 200)
    }

    @Test func whatIsOnALightColorIsDark() {
        #expect(WidgetPictureElementsEdgeColors.isLight(.white, over: .black))
        #expect(!WidgetPictureElementsEdgeColors.isLight(.black, over: .white))
        #expect(!WidgetPictureElementsEdgeColors.isLight(
            UIColor(red: 0.05, green: 0.06, blue: 0.12, alpha: 1),
            over: .black
        ))
        #expect(WidgetPictureElementsEdgeColors.isLight(
            UIColor(red: 0.9, green: 0.88, blue: 0.8, alpha: 1),
            over: .black
        ))
        // A see-through edge shows what is behind it.
        #expect(WidgetPictureElementsEdgeColors.isLight(.clear, over: .white))
        #expect(!WidgetPictureElementsEdgeColors.isLight(.clear, over: .black))
    }

    @Test func aLayerKeepsItsShapeAroundItsAnchor() {
        let layer = WidgetPictureElementsLayer(
            entityId: nil, imagePaths: [:], defaultImagePath: nil,
            position: .init(x: 0.5, y: 0.5), anchor: .init(x: 0.5, y: 0.5), width: 0.5, blendMode: nil
        )
        let frame = WidgetPictureElementsRenderer.frame(
            of: layer, pixelSize: CGSize(width: 400, height: 100), in: CGSize(width: 200, height: 100)
        )
        #expect(frame == CGRect(x: 50, y: 37.5, width: 100, height: 25))
    }

    @Test func aLayerIsAsSeeThroughAsTheCardMakesIt() throws {
        var layer = WidgetPictureElementsLayer(
            entityId: nil, imagePaths: [:], defaultImagePath: nil,
            position: .init(x: 0.5, y: 0.5), anchor: .init(x: 0.5, y: 0.5), width: 1, blendMode: nil
        )
        #expect(WidgetPictureElementsRenderer.alpha(of: layer) == 1)
        layer.opacity = 0.5
        let picture = try #require(WidgetPictureElementsRenderer.image(
            background: Self.png(.black, width: 100, height: 100),
            layers: [(layer, Self.png(.white, width: 100, height: 100))],
            size: CGSize(width: 100, height: 100),
            rotation: .none,
            scale: 1
        ))
        let gray = try #require(Self.color(of: picture, at: CGPoint(x: 50, y: 50)))
        #expect(gray.allSatisfy { (120 ... 135).contains($0) })
        layer.opacity = 7
        #expect(WidgetPictureElementsRenderer.alpha(of: layer) == 1)
    }

    /// A wide picture turned on its side fills a tall widget, with its icons still on their rooms.
    @available(iOS 17, *)
    @Test func aTurnedPictureTakesItsIconsWithIt() async throws {
        let size = CGSize(width: 100, height: 200)
        func entry(_ rotation: WidgetPictureElementsRotation) async -> WidgetPictureElementsEntry {
            await WidgetPictureElementsTimelineProvider.entry(
                card: nil,
                layout: .init(
                    imagePath: "plan",
                    // Red on the left quarter of the picture, where the icon is.
                    layers: [.init(
                        entityId: nil, imagePaths: [:], defaultImagePath: "lit",
                        position: .init(x: 0.125, y: 0.5), anchor: .init(x: 0.5, y: 0.5), width: 0.25, blendMode: nil
                    )],
                    controls: [.init(
                        id: "1",
                        entityId: "light.kitchen",
                        position: .init(x: 0.125, y: 0.25),
                        action: .toggle
                    )]
                ),
                states: [:],
                size: size,
                scale: 1,
                rotation: rotation
            ) { path in
                path == "plan" ? Self.png(.blue, width: 400, height: 200) : Self.png(.red, width: 100, height: 200)
            }
        }
        // Upright, the picture is as wide as the widget and a quarter of its height.
        let upright = await entry(.none)
        #expect(upright.picture?.size == CGSize(width: 100, height: 50))
        #expect(upright.controls.first?.position == CGPoint(x: 0.125, y: 0.25))

        // Turned left, it fills the widget, and its left is at the bottom.
        let left = await entry(.left)
        let leftPicture = try #require(left.picture)
        #expect(leftPicture.size == CGSize(width: 100, height: 200))
        #expect(left.geometry?.pictureFrame == CGRect(x: 0, y: 0, width: 100, height: 200))
        #expect(Self.color(of: leftPicture, at: .init(x: 50, y: 190)) == [255, 0, 0])
        #expect(Self.color(of: leftPicture, at: .init(x: 50, y: 10)) == [0, 0, 255])
        #expect(left.controls.first?.position == CGPoint(x: 0.25, y: 0.875))

        // Turned right, its left is at the top.
        let right = await entry(.right)
        let rightPicture = try #require(right.picture)
        #expect(Self.color(of: rightPicture, at: .init(x: 50, y: 10)) == [255, 0, 0])
        #expect(Self.color(of: rightPicture, at: .init(x: 50, y: 190)) == [0, 0, 255])
        #expect(right.controls.first?.position == CGPoint(x: 0.75, y: 0.125))
        #expect(WidgetPictureElementsRotation.caseDisplayRepresentations.count == 3)
    }

    @Test func theSmallSizeIsNotOffered() {
        let families = WidgetPictureElementsSupportedFamilies.families
        #expect(!families.contains(.systemSmall))
        #expect(families.contains(.systemMedium))
        #expect(families.contains(.systemLarge))
    }

    @Test func blendModesFollowTheStyleOfTheElement() {
        #expect(WidgetPictureElementsRenderer.blendMode(css: "lighten") == .lighten)
        #expect(WidgetPictureElementsRenderer.blendMode(css: "screen") == .screen)
        #expect(WidgetPictureElementsRenderer.blendMode(css: nil) == .normal)
        #expect(WidgetPictureElementsRenderer.blendMode(css: "difference") == .normal)
    }
}
