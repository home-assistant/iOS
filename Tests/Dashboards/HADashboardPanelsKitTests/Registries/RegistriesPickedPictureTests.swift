#if os(iOS)
@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing
import UIKit

// swiftformat:disable hoistAwait hoistTry

/// The files sent for a picked picture: the part kept in its own pixels, or the picture whole.
@MainActor
struct RegistriesPickedPictureTests {
    /// 40 pixels wide and 20 tall, red on its left half and blue on its right.
    private static func image(orientation: UIImage.Orientation = .up) throws -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let drawn = UIGraphicsImageRenderer(size: CGSize(width: 40, height: 20), format: format).image { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 20, height: 20))
            UIColor.blue.setFill()
            context.fill(CGRect(x: 20, y: 0, width: 20, height: 20))
        }
        return try UIImage(cgImage: #require(drawn.cgImage), scale: 1, orientation: orientation)
    }

    @Test func theCropIsInThePicturesOwnPixels() throws {
        let data = try #require(try Self.image().pngData())
        let picture = RegistriesPickedPicture(data: data, type: .png)
        let file = try #require(picture.cropped(to: CGRect(x: 20, y: 0, width: 15, height: 10), quality: 0.75))

        #expect(file.type == .png)
        let kept = try #require(UIImage(data: file.data)?.cgImage)
        #expect(kept.width == 15 && kept.height == 10)
    }

    @Test func aPhotoIsCroppedTheWayItIsSeen() throws {
        let data = try #require(try Self.image(orientation: .right).jpegData(compressionQuality: 1))
        let picture = RegistriesPickedPicture(data: data, type: .jpeg)

        #expect(picture.image?.size == CGSize(width: 20, height: 40))
        let file = try #require(picture.cropped(to: CGRect(x: 0, y: 20, width: 20, height: 20), quality: 0.75))
        #expect(file.type == .jpeg)
        #expect(UIImage(data: file.data)?.size == CGSize(width: 20, height: 20))
    }

    @Test func anAnimationIsCroppedAsAPNG() throws {
        let data = try #require(try Self.image().pngData())
        let picture = RegistriesPickedPicture(data: data, type: .gif)
        #expect(picture.cropped(to: CGRect(x: 0, y: 0, width: 5, height: 5), quality: 1)?.type == .png)
    }

    @Test func theOriginalIsSentAsItIsWhenTheServerTakesIt() throws {
        let data = try #require(try Self.image().pngData())
        let known = try #require(RegistriesPickedPicture(data: data, type: .png).original(quality: 0.75))
        #expect(known.data == data && known.type == .png)

        let other = try #require(RegistriesPickedPicture(data: data, type: .unknown).original(quality: 0.75))
        #expect(other.data != data && other.type == .jpeg)
    }

    @Test func aFileThatIsNoPictureHasNone() {
        let picture = RegistriesPickedPicture(data: Data("text".utf8), type: .unknown)
        #expect(picture.image == nil)
        #expect(picture.original(quality: 1) == nil)
        #expect(picture.cropped(to: CGRect(x: 0, y: 0, width: 1, height: 1), quality: 1) == nil)
    }
}
#endif
