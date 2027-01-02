import HADashboardUIKit
import SwiftUI

/// Asks which part of a picture is kept (`image-cropper-dialog`), in a sheet: "Crop" hands back
/// the file of the part selected, "Use original" the picture as it is, which is only offered when
/// it already has the shape asked for.
struct RegistriesPictureCropSheet: View {
    @Environment(\.registriesStrings) private var strings
    let picture: RegistriesPickedPicture
    let crop: RegistriesPictureCrop
    let onDone: (Data, RegistriesPictureType) -> Void

    var body: some View {
        HAImageCropperDialog(
            image: picture.image,
            isRound: crop.isRound,
            aspectRatio: crop.aspectRatio,
            labels: HAImageCropperLabels(
                title: strings.pictureCropTitle,
                crop: strings.pictureCrop,
                useOriginal: strings.pictureUseOriginal,
                cancel: strings.cancel,
                loadError: strings.pictureLoadError
            ),
            onCrop: { finish(picture.cropped(to: $0, quality: crop.quality)) },
            onUseOriginal: acceptsOriginal ? { finish(picture.original(quality: crop.quality)) } : nil
        )
    }

    private var acceptsOriginal: Bool {
        picture.image.map { crop.acceptsOriginal(width: $0.size.width, height: $0.size.height) } ?? false
    }

    private func finish(_ file: (data: Data, type: RegistriesPictureType)?) {
        if let file {
            onDone(file.data, file.type)
        }
    }
}

#Preview {
    RegistriesPictureCropSheet(
        picture: RegistriesPickedPicture(data: RegistriesPreviewFixtures.picture.pngData() ?? Data(), type: .png),
        crop: .person,
        onDone: { _, _ in }
    )
}
