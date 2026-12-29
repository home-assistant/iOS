import HADashboardPanelsKit
import Shared
import SwiftUI

/// The dialog that manages who may open a Matter lock (`dialog-matter-lock-manage`), in a sheet
/// with a navigation stack of its own: the lock's users, each with its kind of access and how many
/// credentials it has, opened to be edited or deleted after asking in the frontend's words, and
/// the button that adds one with a PIN code. A lock that manages no users, or none of the
/// credentials this page knows, says so with the way to the documentation.
struct MatterLockManageSheet<Host: DashboardIntegrationsHost>: View {
    /// The page of the documentation the frontend links to.
    private static var documentation: URL? {
        URL(string: "https://www.home-assistant.io/integrations/matter/#lock-user-and-credential-management")
    }

    @Environment(\.openURL) private var openURL
    @ObservedObject private var host: Host
    private let entityId: String
    @State private var state = DashboardSystemLoadState<MatterLockInfo>.loading
    @State private var users: [MatterLockUser] = []
    @State private var isEditing = false
    /// The user the editor is open for; `nil` for a new one.
    @State private var edited: MatterLockUser?
    @State private var confirmation: IntegrationConfirmation?

    init(host: Host, entityId: String) {
        self.host = host
        self.entityId = entityId
    }

    var body: some View {
        Group {
            switch state {
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(
                    failure: .some(
                        [FrontendStrings.uiPanelConfigMatterLockErrorsLoadFailed, message].compactMap { $0 }
                            .joined(separator: "\n")
                    )
                )
            case let .loaded(lock):
                content(lock)
            }
        }
        .navigationTitle(FrontendStrings.uiPanelConfigMatterLockDialogTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                CloseButton()
            }
        }
        .navigationDestination(isPresented: $isEditing) {
            if let lock = state.value {
                MatterLockUserEditPage(host: host, entityId: entityId, lock: lock, user: edited) {
                    Task {
                        await load()
                    }
                }
            }
        }
        .integrationConfirmation($confirmation)
        .task(id: entityId) {
            await load()
        }
    }

    @ViewBuilder
    private func content(_ lock: MatterLockInfo) -> some View {
        IntegrationPageScroll {
            if !lock.supportsUserManagement {
                HAAlertView(FrontendStrings.uiPanelConfigMatterLockErrorsNoUserManagement, alertType: .warning)
                documentationLink
            } else {
                if lock.supportedCredentialTypes.isEmpty {
                    HAAlertView(
                        FrontendStrings.uiPanelConfigMatterLockErrorsNoCredentialTypesSupported,
                        alertType: .warning
                    )
                    documentationLink
                } else if !lock.supportsPin {
                    HAAlertView(FrontendStrings.uiPanelConfigMatterLockErrorsPinNotSupported, alertType: .info)
                    documentationLink
                }
                let occupied = users.filter { $0.userStatus != .available }
                if occupied.isEmpty {
                    Text(FrontendStrings.uiPanelConfigMatterLockUsersNoUsers)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding(DesignSystem.Spaces.two)
                } else {
                    HAGroupedList(header: FrontendStrings.uiPanelConfigMatterLockUsersTitle) {
                        ForEach(occupied) { user in
                            row(user)
                        }
                    }
                }
            }
        }
        .dashboardBottomButtons {
            if lock.supportsUserManagement, lock.supportsPin {
                Button {
                    edited = nil
                    isEditing = true
                } label: {
                    Text(FrontendStrings.uiPanelConfigMatterLockUsersAdd)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.primaryButton)
            }
        }
    }

    private var documentationLink: some View {
        Button(FrontendStrings.uiPanelConfigMatterLockErrorsLearnMore) {
            if let url = Self.documentation {
                openURL(url)
            }
        }
        .haFont(.system(size: 14))
    }

    /// A user: a tap edits it, the bin deletes it after asking.
    private func row(_ user: MatterLockUser) -> some View {
        HStack(spacing: .zero) {
            HAListItemButton(
                headline: Self.name(of: user),
                supportingText: summary(of: user),
                icon: .lockIcon,
                endIcon: nil
            ) {
                edited = user
                isEditing = true
            }
            Button {
                ask(user)
            } label: {
                Image(systemSymbol: .trash)
                    .frame(width: 44, height: 44)
            }
            .haTextTint(opacity: 0.75)
            .accessibilityLabel(FrontendStrings.uiCommonDelete)
        }
        .haThemedText()
        .background(Color.haCardBackground)
    }

    /// A user's name, or "User 3" for one that has none, as the frontend writes it.
    static func name(of user: MatterLockUser) -> String {
        user.userName.flatMap { $0.isEmpty ? nil : $0 } ?? "User \(user.userIndex.map(String.init) ?? "")"
    }

    /// "Full access - 2 credentials".
    private func summary(of user: MatterLockUser) -> String {
        let type = MatterWords.lockUserType(user.userType)
        guard !user.credentials.isEmpty else {
            return type
        }
        return "\(type) - \(user.credentials.count) \(FrontendStrings.uiPanelConfigMatterLockUsersCredentials.lowercased())"
    }

    private func ask(_ user: MatterLockUser) {
        guard let index = user.userIndex else {
            return
        }
        confirmation = IntegrationConfirmation(
            title: FrontendStrings.uiPanelConfigMatterLockUsersDelete,
            text: FrontendStrings.format(
                FrontendStrings.uiPanelConfigMatterLockConfirmDeleteUser,
                ["name": Self.name(of: user)]
            ),
            confirm: FrontendStrings.uiCommonDelete
        ) {
            // Some locks remove the user themselves once its last credential is gone, and then
            // refuse this: the list is read again either way, as the frontend does.
            _ = await host.integrations(.matter(.clearLockUser(entityId: entityId, userIndex: index)))
            await load()
        }
    }

    private func load() async {
        switch await host.integrations(.matter(.lockInfo(entityId: entityId))) {
        case let .failure(failure):
            state = .failed(failure.message)
        case let .success(answer):
            let lock = MatterLockInfo(value: MatterLockInfo.response(in: answer, entityId: entityId) ?? .null)
            if lock.supportsUserManagement,
               case let .success(answer) = await host.integrations(.matter(.lockUsers(entityId: entityId))) {
                users = MatterLockUser.list(from: MatterLockInfo.response(in: answer, entityId: entityId) ?? .null)
            }
            state = .loaded(lock)
        }
    }
}

#Preview {
    NavigationStack {
        MatterLockManageSheet(host: DashboardIntegrationsPreviewFixtures.host(), entityId: "lock.front_door")
    }
}
