import HADashboardUIKit
import SwiftUI

/// The user's own name and picture (`dialog-edit-profile`), in a sheet. The picture is cropped to
/// a circle and uploaded when it is picked; "Save" waits for a change and sends only what changed.
/// A user linked to no person, or to one configured in YAML, is told why there is no picture to
/// change.
struct DashboardEditProfileSheet<Host: DashboardRegistriesHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @Environment(\.registriesStrings) private var registriesStrings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var host: Host
    @State private var editor: ProfileEditor
    @State private var error: String?
    @State private var isSaving = false
    @State private var isUploading = false
    /// Reads the user again once the server took the change.
    private let onSave: () async -> Void

    init(host: Host, user: ProfileUser, onSave: @escaping () async -> Void) {
        self.host = host
        self.onSave = onSave
        _editor = State(initialValue: ProfileEditor(
            user: user,
            person: ProfilePerson(userId: user.id, states: host.context.states.all)
        ))
    }

    var body: some View {
        NavigationStack {
            HAFormPage(spacing: DesignSystem.Spaces.two) {
                Group {
                    if let error {
                        Section {
                            HAAlertView(error, alertType: .error)
                        }
                    }
                    Section {
                        switch editor.person {
                        case .editable:
                            RegistriesPictureField(
                                host: host,
                                value: $editor.picture,
                                crop: .person,
                                onUploadingChange: { isUploading = $0 }
                            )
                        case .readOnly:
                            HAAlertView(strings.profileEditPictureReadOnly, alertType: .info)
                        case .unlinked:
                            HAAlertView(strings.profileEditNoPerson, alertType: .info)
                        }
                    }
                    VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                        HAInput(
                            label: strings.profileEditName,
                            text: $editor.name,
                            isRequired: true,
                            keepsCase: true
                        )
                        .textContentType(.name)
                        if editor.isNameMissing {
                            HAInputHelperText(strings.profileEditNameRequired)
                                .foregroundStyle(Color.haErrorColor)
                        } else if let nameHelper {
                            HAInputHelperText(nameHelper)
                        }
                    }
                }
                .disabled(isSaving)
            }
            .navigationTitle(strings.profileEditProfile)
            .navigationBarTitleDisplayMode(.inline)
            .interactiveDismissDisabled(isSaving || isUploading || editor.isDirty)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(strings.cancelLabel) {
                        dismiss()
                    }
                    .disabled(isSaving)
                }
                ToolbarItem(placement: .confirmationAction) {
                    if isSaving || isUploading {
                        ProgressView()
                    } else {
                        Button(registriesStrings.save) {
                            Task {
                                await save()
                            }
                        }
                        .disabled(!editor.canSave)
                    }
                }
            }
        }
        .haSoftTopEdge()
        .onChange(of: editor) { _ in
            error = nil
        }
    }

    private var nameHelper: String? {
        switch editor.person {
        case .editable: strings.profileEditNameHelper
        case .readOnly: strings.profileEditNameHelperReadOnly
        case .unlinked: nil
        }
    }

    private func save() async {
        guard editor.canSave, !isSaving else {
            return
        }
        isSaving = true
        defer { isSaving = false }
        switch await host.profile(editor.request) {
        case .success:
            await onSave()
            dismiss()
        case let .failure(failure):
            error = failure.message ?? registriesStrings.unknownError
        }
    }
}

#Preview {
    DashboardEditProfileSheet(
        host: DashboardRegistriesPreviewHost(),
        user: ProfileUser(id: "preview-user", name: "Alex Johnson"),
        onSave: {}
    )
}
