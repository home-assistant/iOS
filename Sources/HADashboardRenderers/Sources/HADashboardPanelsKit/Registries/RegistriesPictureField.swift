import HADashboardUIKit
import PhotosUI
import SwiftUI

/// The picture of an area or a person (`ha-picture-upload`): the picture with the button that
/// clears it, or the button that picks one from the device's photos, which is cropped, uploaded to
/// the server and kept by its address. A JPEG, a PNG or a GIF stays what it is; any other picture,
/// as the photos' own format, is sent as a JPEG.
struct RegistriesPictureField<Host: DashboardRegistriesHost>: View {
    @Environment(\.haComponentStyle) private var style
    @Environment(\.haRadii) private var radii
    @Environment(\.registriesStrings) private var strings
    @ObservedObject var host: Host
    /// The picture's address, `nil` for none.
    @Binding var value: String?
    /// How the picture is cropped.
    let crop: RegistriesPictureCrop
    /// Told when an upload starts and ends, for the form to wait for it.
    var onUploadingChange: (Bool) -> Void = { _ in }
    @State private var picked: PhotosPickerItem?
    @State private var picture: UIImage?
    /// The picture being cropped.
    @State private var cropping: RegistriesPickedPicture?
    @State private var isUploading = false
    @State private var failure: String?

    /// The side of the picture, and how tall the button that picks one is: on a row of the system's
    /// forms the button is as tall as its words.
    private var side: CGFloat { style == .platformRow ? 64 : 120 }

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            if let failure {
                HAAlertView(failure.isEmpty ? strings.unknownError : failure, alertType: .error)
            }
            if value != nil {
                HStack(spacing: DesignSystem.Spaces.two) {
                    Group {
                        if let picture {
                            Image(uiImage: picture)
                                .resizable()
                                .scaledToFill()
                        } else {
                            Color(uiColor: .secondarySystemFill)
                        }
                    }
                    .frame(width: side, height: side)
                    .clipShape(RoundedRectangle(
                        cornerRadius: crop.isRound ? side / 2 : radii(DesignSystem.CornerRadius.one)
                    ))
                    .accessibilityLabel(strings.pictureCurrent)
                    HAFormButton(strings.pictureClear, role: .destructive) {
                        value = nil
                    }
                }
            } else {
                PhotosPicker(selection: $picked, matching: .images) {
                    HStack(spacing: DesignSystem.Spaces.one) {
                        if isUploading {
                            ProgressView()
                        } else {
                            MaterialDesignIconsImage(icon: .imagePlusIcon, size: 24)
                        }
                        Text(strings.pictureAdd)
                    }
                    .frame(
                        maxWidth: .infinity,
                        minHeight: style == .platformRow ? nil : side,
                        alignment: style == .platformRow ? .leading : .center
                    )
                    .overlay {
                        if style != .platformRow {
                            RoundedRectangle(cornerRadius: radii(DesignSystem.CornerRadius.one))
                                .strokeBorder(Color(uiColor: .separator), style: StrokeStyle(lineWidth: 1, dash: [4]))
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.borderless)
                .disabled(isUploading)
                HAInputHelperText(strings.pictureFormats)
            }
        }
        .task(id: value) {
            guard let value, !value.isEmpty else {
                picture = nil
                return
            }
            picture = await host.context.loadImageData(.serverPath(value)).flatMap(UIImage.init(data:))
        }
        .onChange(of: picked) { item in
            guard let item else {
                return
            }
            picked = nil
            Task { await load(item) }
        }
        .onChange(of: isUploading) { isUploading in
            onUploadingChange(isUploading)
        }
        .sheet(item: $cropping) { picture in
            RegistriesPictureCropSheet(picture: picture, crop: crop) { data, type in
                Task { await upload(data, type: type) }
            }
            .environment(\.registriesStrings, strings)
        }
    }

    private func load(_ item: PhotosPickerItem) async {
        failure = nil
        isUploading = true
        defer { isUploading = false }
        guard let picture = try? await RegistriesPickedPicture(item: item) else {
            failure = strings.pictureUnsupported
            return
        }
        cropping = picture
    }

    private func upload(_ data: Data, type: RegistriesPictureType) async {
        guard let request = RegistriesPicture.upload(data, type: type) else {
            failure = strings.pictureUnsupported
            return
        }
        guard data.count <= RegistriesPicture.maximumByteCount else {
            failure = strings.pictureTooLarge(type.fileName ?? "")
            return
        }
        isUploading = true
        defer { isUploading = false }
        switch await host.registries(request) {
        case let .success(answer):
            value = RegistriesPicture.address(uploaded: answer)
        case let .failure(error):
            failure = error.message ?? ""
        }
    }
}

extension RegistriesPictureField {
    /// The picture field of a form that keeps the picture's address under `picture`, drawn under
    /// one of the form's fields.
    static func inset(host: Host, after field: String, crop: RegistriesPictureCrop) -> RegistriesFormInset {
        RegistriesFormInset(after: field) { data, isBusy in
            AnyView(RegistriesPictureField(
                host: host,
                value: Binding(
                    get: { data.wrappedValue["picture"]?.stringValue },
                    set: { data.wrappedValue["picture"] = $0.map(HADashboardValue.string) }
                ),
                crop: crop,
                onUploadingChange: { isBusy.wrappedValue = $0 }
            ))
        }
    }
}

#Preview {
    RegistriesPictureField(host: DashboardRegistriesPreviewHost(), value: .constant(nil), crop: .area)
        .padding()
}
