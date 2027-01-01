import HADashboardUIKit
import PhotosUI
import SwiftUI

/// A picture picked from the device's photos, before it is cropped and uploaded.
struct RegistriesPickedPicture: Identifiable {
    let id = UUID()
    /// The file as it was picked.
    let data: Data
    /// Its kind, ``RegistriesPictureType/unknown`` for one the server does not take as it is.
    let type: RegistriesPictureType
    /// The picture, the right way up, whose size is in pixels. `nil` for a file that is no picture.
    let image: UIImage?

    init(data: Data, type: RegistriesPictureType) {
        self.data = data
        self.type = type
        self.image = UIImage(data: data).flatMap(Self.upright)
    }

    init(item: PhotosPickerItem) async throws {
        guard let data = try await item.loadTransferable(type: Data.self) else {
            throw CocoaError(.fileReadUnknown)
        }
        self.init(
            data: data,
            type: RegistriesPictureType(mimeType: item.supportedContentTypes.first?.preferredMIMEType)
        )
    }

    /// The file sent when the picture is kept whole: as it is when the server takes its kind, else
    /// as a JPEG.
    func original(quality: Double) -> (data: Data, type: RegistriesPictureType)? {
        guard type == .unknown else {
            return (data, type)
        }
        return image?.jpegData(compressionQuality: quality).map { ($0, .jpeg) }
    }

    /// The file sent when a part of the picture is kept, in that part's own pixels. A picture that
    /// can be see-through stays so, as a PNG; an animation keeps its first frame.
    func cropped(to rect: CGRect, quality: Double) -> (data: Data, type: RegistriesPictureType)? {
        guard let kept = image?.cgImage?.cropping(to: rect).map(UIImage.init(cgImage:)) else {
            return nil
        }
        switch type {
        case .png, .gif: return kept.pngData().map { ($0, .png) }
        case .jpeg, .unknown: return kept.jpegData(compressionQuality: quality).map { ($0, .jpeg) }
        }
    }

    /// The picture as it is seen, a point to a pixel: a photo is often kept lying on its side.
    private static func upright(_ image: UIImage) -> UIImage? {
        guard let cgImage = image.cgImage else {
            return nil
        }
        if image.imageOrientation == .up {
            return UIImage(cgImage: cgImage)
        }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let size = CGSize(width: image.size.width * image.scale, height: image.size.height * image.scale)
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
    }
}
