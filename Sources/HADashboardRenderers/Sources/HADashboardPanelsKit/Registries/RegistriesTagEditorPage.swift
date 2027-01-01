import HADashboardUIKit
import SwiftUI

/// The tag editor (`dialog-tag-detail`): a new tag, or one that exists with the QR code that stands for it
/// and the button that deletes it after asking.
struct RegistriesTagEditorPage<Host: DashboardRegistriesHost>: View {
    @Environment(\.registriesStrings) private var strings
    @ObservedObject var host: Host
    /// What is changed, `nil` for something new.
    let tag: ConfigTag?
    var onDone: () -> Void = {}

    var body: some View {
        RegistriesFormPage(
            host: host,
            title: tag == nil ? strings.tagNew : strings.tagDetails,
            fields: RegistriesTagEditor.fields(isNew: tag == nil),
            data: RegistriesTagEditor.data(of: tag),
            labels: RegistriesTagEditor.labels(strings),
            helpers: RegistriesTagEditor.helpers(strings),
            saveTitle: tag == nil ? strings.create : strings.update,
            isNew: tag == nil,
            needsChange: tag != nil,
            save: { await host.registriesError(RegistriesTagEditor.request($0, tagId: tag?.id)) },
            deletion: tag.map { tag in
                RegistriesDeletion(
                    button: strings.delete,
                    title: strings.tagDeleteTitle,
                    text: strings.tagDeleteText(tag.displayName),
                    confirm: strings.delete,
                    run: { await host.registriesError(.deleteTag(tagId: tag.id)) }
                )
            },
            onDone: onDone,
            header: { _ in EmptyView() },
            footer: { _ in
                if let tag {
                    VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                        HAInputHelperText(strings.tagUsage)
                        HAQRCode(data: RegistriesTagEditor.qrCodeData(tagId: tag.id), errorCorrectionLevel: .quartile)
                            .frame(maxWidth: 200)
                            .frame(maxWidth: .infinity)
                            .accessibilityLabel(strings.tagQRCode(tag.displayName))
                        HAListItemText(headline: strings.tagId, supportingText: tag.id)
                    }
                }
            }
        )
    }
}

#Preview {
    NavigationStack {
        RegistriesTagEditorPage(host: DashboardRegistriesPreviewHost(), tag: nil)
    }
}
