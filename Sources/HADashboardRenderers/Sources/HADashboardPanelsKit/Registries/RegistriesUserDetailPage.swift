import HADashboardUIKit
import SwiftUI

/// A user's details (`dialog-user-detail`): their id and badges, their name, the buttons that
/// change their username and password for the owner, whether they are active, local only and an
/// administrator, and the button that deletes them after asking. A system user is only shown.
struct RegistriesUserDetailPage<Host: DashboardRegistriesHost>: View {
    @Environment(\.registriesStrings) private var strings
    @ObservedObject var host: Host
    let user: ConfigUser
    let viewerIsOwner: Bool
    /// Asks the users page for the dialog that changes the username or the password.
    let onChangeCredentials: (RegistriesUserTarget) -> Void
    let onDone: () -> Void

    var body: some View {
        RegistriesFormPage(
            host: host,
            title: user.name.isEmpty ? strings.userUnnamed : user.name,
            fields: RegistriesUserEditor.detailFields(of: user),
            data: RegistriesUserEditor.data(of: user),
            labels: RegistriesUserEditor.labels(strings),
            helpers: RegistriesUserEditor.helpers(strings),
            saveTitle: strings.save,
            needsChange: true,
            validate: { _ in user.isSystemGenerated ? strings.userSystemReadOnly : nil },
            save: { await host.registriesError(RegistriesUserEditor.updateRequest($0, userId: user.id)) },
            deletion: RegistriesUserEditor.canDelete(user) ? RegistriesDeletion(
                button: strings.userDelete,
                title: strings.userDeleteTitle(user.name),
                text: strings.userDeleteText,
                confirm: strings.delete,
                run: { await host.registriesError(.deleteUser(userId: user.id)) }
            ) : nil,
            onDone: onDone,
            header: { _ in
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                    HAListItemText(headline: strings.userId, supportingText: user.id)
                    let badges = RegistriesUserEditor.badges(of: user, strings: strings)
                    if !badges.isEmpty {
                        HStack(spacing: DesignSystem.Spaces.one) {
                            ForEach(badges, id: \.self) { badge in
                                HALabel(badge)
                            }
                        }
                    }
                    if let username = user.username {
                        HAListItemText(headline: strings.userUsername, supportingText: username)
                    }
                    if RegistriesUserEditor.canChangeCredentials(of: user, viewerIsOwner: viewerIsOwner) {
                        HStack(spacing: DesignSystem.Spaces.one) {
                            Button(strings.userChangeUsername) {
                                onChangeCredentials(.changeUsername(user))
                            }
                            Button(strings.userChangePassword) {
                                onChangeCredentials(.changePassword(user))
                            }
                        }
                        .buttonStyle(.secondaryButton)
                    }
                }
            },
            footer: { data in
                if user.isSystemGenerated {
                    HAAlertView(strings.userSystemReadOnly, alertType: .info)
                } else if data.wrappedValue["admin"]?.boolValue != true {
                    HAAlertView(strings.userPrivilegesNote, alertType: .info)
                }
            }
        )
    }
}

#Preview {
    NavigationStack {
        RegistriesUserDetailPage(
            host: DashboardRegistriesPreviewHost(),
            user: ConfigUser(id: "1", name: "Anne", username: "anne", groups: [.admin]),
            viewerIsOwner: true,
            onChangeCredentials: { _ in },
            onDone: {}
        )
    }
}
