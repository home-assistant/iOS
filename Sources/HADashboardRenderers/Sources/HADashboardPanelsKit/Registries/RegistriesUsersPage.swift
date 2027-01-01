import HADashboardUIKit
import SwiftUI

/// The users page of Home Assistant's settings (`ha-config-users`) with its dialogs
/// (`dialog-add-user`, `dialog-user-detail`, `dialog-admin-change-password`): each user with
/// their username, group and badges; a user opens their details, where an administrator changes
/// their name, whether they are active, local only or an administrator, and deletes them after
/// asking; the owner also changes their username and password. The bar's plus adds a user.
public struct RegistriesUsersPage<Host: DashboardRegistriesHost>: View {
    @Environment(\.registriesStrings) private var strings
    @ObservedObject private var host: Host
    @State private var presenting: RegistriesUserTarget?
    @State private var reloadToken = 0
    @State private var viewerIsOwner = false
    @State private var notice: String?

    public init(host: Host) {
        self.host = host
    }

    public var body: some View {
        RegistriesListPage(
            title: strings.usersTitle,
            reloadToken: reloadToken,
            load: {
                let users = await host.config(.users, ConfigUser.list(from:))
                let viewerId = host.context.hass.user?.id
                viewerIsOwner = users?.first { $0.id == viewerId }?.isOwner ?? false
                return users
            },
            content: { users in
                Section {
                    ForEach(users) { user in
                        RegistriesRowButton(
                            title: user.name.isEmpty ? strings.userUnnamed : user.name,
                            lines: [
                                [user.username, user.groups.first.map(strings.userGroup)].compactMap { $0 }
                                    .filter { !$0.isEmpty }
                                    .joined(separator: DashboardEntityPresenter.separator),
                                RegistriesUserEditor.badges(of: user, strings: strings)
                                    .joined(separator: DashboardEntityPresenter.separator),
                            ].filter { !$0.isEmpty },
                            isDimmed: !user.isActive,
                            action: { presenting = .details(user) },
                            icon: { DashboardConfigIcon(icon: user.isSystemGenerated ? .robotIcon : .accountIcon) }
                        )
                    }
                }
            }
        )
        .toolbar {
            RegistriesAddButton(title: strings.userAdd) { presenting = .add }
        }
        .registriesSheet(host: host, item: $presenting) { target in
            switch target {
            case .add:
                addPage
            case let .details(user):
                RegistriesUserDetailPage(
                    host: host,
                    user: user,
                    viewerIsOwner: viewerIsOwner,
                    onChangeCredentials: { presenting = $0 },
                    onDone: { reloadToken += 1 }
                )
            case let .changePassword(user):
                changePasswordPage(user)
            case let .changeUsername(user):
                changeUsernamePage(user)
            }
        }
        .alert(notice ?? "", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } })) {
            Button(strings.ok, role: .cancel) {}
        }
    }

    private var addPage: some View {
        RegistriesFormPage(
            host: host,
            title: strings.userAdd,
            fields: RegistriesUserEditor.addFields,
            data: ["local_only": false, "admin": false],
            labels: RegistriesUserEditor.labels(strings),
            helpers: RegistriesUserEditor.helpers(strings),
            saveTitle: strings.create,
            isNew: true,
            validate: { RegistriesUserEditor.passwordProblem($0, strings: strings) },
            save: { await add($0) },
            onDone: { reloadToken += 1 },
            header: { _ in EmptyView() },
            footer: { data in
                if data.wrappedValue["admin"]?.boolValue != true {
                    HAAlertView(strings.userPrivilegesNote, alertType: .info)
                }
            }
        )
    }

    /// Makes the user, then gives them their username and password; when the server refuses
    /// those, the user just made is deleted again, as the dialog does.
    private func add(_ data: [String: HADashboardValue]) async -> String? {
        switch await host.registries(RegistriesUserEditor.createRequest(data)) {
        case let .failure(error):
            return error.message ?? ""
        case let .success(answer):
            guard let userId = RegistriesUserEditor.createdUserId(answer) else {
                return nil
            }
            let failure = await host.registriesError(RegistriesUserEditor.credentialsRequest(data, userId: userId))
            if failure != nil {
                _ = await host.registries(.deleteUser(userId: userId))
            }
            return failure
        }
    }

    private func changePasswordPage(_ user: ConfigUser) -> some View {
        RegistriesFormPage(
            host: host,
            title: strings.userChangePassword,
            fields: RegistriesUserEditor.passwordFields,
            data: [:],
            labels: [
                "password": strings.userNewPassword,
                "password_confirm": strings.userPasswordConfirm,
            ],
            saveTitle: strings.userChange,
            validate: { RegistriesUserEditor.passwordProblem($0, strings: strings) },
            save: { data in
                await host.registriesError(
                    .adminChangePassword(userId: user.id, password: data["password"]?.stringValue ?? "")
                )
            },
            onDone: { notice = strings.userPasswordChanged }
        )
    }

    private func changeUsernamePage(_ user: ConfigUser) -> some View {
        RegistriesFormPage(
            host: host,
            title: strings.userChangeUsername,
            fields: [
                HADashboardFormField(
                    name: "username",
                    kind: .selector(.text(HADashboardTextSelector(autocomplete: "username"))),
                    isRequired: true
                ),
            ],
            data: ["username": .string(user.username ?? "")],
            labels: ["username": strings.userNewUsername],
            saveTitle: strings.userChange,
            needsChange: true,
            save: { data in
                await host.registriesError(
                    .adminChangeUsername(userId: user.id, username: RegistriesFormValues.text(data["username"]))
                ).map { $0.isEmpty ? strings.userChangeUsernameFailed : $0 }
            },
            onDone: {
                notice = strings.userUsernameChanged
                reloadToken += 1
            }
        )
    }
}

#Preview {
    NavigationStack {
        RegistriesUsersPage(host: DashboardRegistriesPreviewHost())
    }
}
