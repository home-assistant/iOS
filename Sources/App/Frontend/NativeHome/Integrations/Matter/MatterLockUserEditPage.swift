import HADashboardPanelsKit
import Shared
import SwiftUI

/// The dialog that adds a user to a Matter lock or edits one (`dialog-matter-lock-user-edit`),
/// pushed inside the lock's sheet: the user's name, for a new user the PIN code it opens the lock
/// with, and its kind of access. A new user is made by its credential, which the lock gives a
/// user to, and is then named; an existing one is renamed or given another kind of access. What
/// is wrong with the form, or what the lock refused, is said above it.
struct MatterLockUserEditPage<Host: DashboardIntegrationsHost>: View {
    /// The longest name a lock keeps.
    private static var nameLimit: Int { 10 }

    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    private let entityId: String
    private let lock: MatterLockInfo
    private let user: MatterLockUser?
    private let onSaved: () -> Void
    @State private var name: String
    @State private var type: String?
    @State private var pin = ""
    @State private var isSaving = false
    @State private var error: String?

    init(host: Host, entityId: String, lock: MatterLockInfo, user: MatterLockUser?, onSaved: @escaping () -> Void) {
        self.host = host
        self.entityId = entityId
        self.lock = lock
        self.user = user
        self.onSaved = onSaved
        _name = State(initialValue: user?.userName ?? "")
        _type = State(initialValue: (user?.userType ?? .unrestrictedUser).rawValue)
    }

    private var isNew: Bool {
        user == nil
    }

    private var userType: MatterLockUserType {
        MatterLockUserType(name: type)
    }

    private var isDirty: Bool {
        name != (user?.userName ?? "") || userType != (user?.userType ?? .unrestrictedUser) || !pin.isEmpty
    }

    private var canSave: Bool {
        !isSaving && (isNew ? lock.supportsPin : isDirty)
    }

    var body: some View {
        IntegrationPageScroll {
            if let error {
                HAAlertView(error, alertType: .error)
            }
            HAInput(label: FrontendStrings.uiPanelConfigMatterLockUsersName, text: $name, keepsCase: true)
                .onChange(of: name) { value in
                    if value.count > Self.nameLimit {
                        name = String(value.prefix(Self.nameLimit))
                    }
                }
            if isNew, lock.supportsPin {
                HAInput(
                    label: FrontendStrings.uiPanelConfigMatterLockCredentialsData,
                    text: $pin,
                    placeholder: FrontendStrings.format(
                        FrontendStrings.uiPanelConfigMatterLockErrorsPinPlaceholder,
                        ["min": String(lock.pinMinimum), "max": String(lock.pinMaximum)]
                    ),
                    isRequired: true,
                    type: .password
                )
                .onChange(of: pin) { value in
                    // Digits only, and no more than the lock takes.
                    let digits = String(value.filter { $0.isASCII && $0.isNumber }.prefix(lock.pinMaximum))
                    if digits != value {
                        pin = digits
                    }
                }
            }
            if isNew, !lock.supportsPin {
                HAAlertView(
                    FrontendStrings.uiPanelConfigMatterLockErrorsNoCredentialTypesSupported,
                    alertType: .warning
                )
            }
            Text(FrontendStrings.uiPanelConfigMatterLockUsersType)
                .haFont(.system(size: 14, weight: .medium))
            HASelectBox(
                options: MatterLockUserType.simple.map {
                    HASelectBoxOption(
                        id: $0.rawValue,
                        label: MatterWords.lockSimpleUserType($0).label,
                        description: MatterWords.lockSimpleUserType($0).description
                    )
                },
                selection: $type
            )
        }
        .navigationTitle(
            isNew ? FrontendStrings.uiPanelConfigMatterLockUsersAdd : FrontendStrings
                .uiPanelConfigMatterLockUsersEdit
        )
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button(isNew ? FrontendStrings.uiPanelConfigMatterLockUsersAdd : FrontendStrings.uiCommonSave) {
                    Task {
                        await save()
                    }
                }
                .disabled(!canSave)
            }
        }
    }

    private func save() async {
        error = nil
        if let problem = MatterLockUserFormError.check(name: name, pin: pin, isNew: isNew, lock: lock) {
            error = MatterWords.lockFormError(problem)
            return
        }
        isSaving = true
        defer { isSaving = false }
        let failure = await Self.send(
            host: host,
            entityId: entityId,
            user: user,
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            pin: pin,
            type: userType
        )
        if let failure {
            error = failure.message ?? FrontendStrings.uiPanelConfigMatterLockErrorsSaveFailed
            return
        }
        onSaved()
        dismiss()
    }

    /// Sends what the form holds, as the frontend does: an existing user is renamed and given its
    /// kind of access; a new one is made by its PIN credential, which the lock gives a user to,
    /// and that user is then named. What the lock refused, or `nil` once it is done.
    static func send(
        host: Host,
        entityId: String,
        user: MatterLockUser?,
        name: String,
        pin: String,
        type: MatterLockUserType
    ) async -> DashboardPanelError? {
        if let user {
            let parameters = MatterLockUserParameters(userIndex: user.userIndex, userName: name, userType: type)
            return await failure(of: host.integrations(.matter(.setLockUser(entityId: entityId, parameters))))
        }
        let credential = MatterLockCredentialParameters(credentialType: .pin, credentialData: pin, userType: type)
        switch await host.integrations(.matter(.setLockCredential(entityId: entityId, credential))) {
        case let .failure(failure):
            return failure
        case let .success(answer):
            guard let index = MatterLockInfo.response(in: answer, entityId: entityId)?["user_index"]?.intValue else {
                return nil
            }
            let named = MatterLockUserParameters(userIndex: index, userName: name)
            return await failure(of: host.integrations(.matter(.setLockUser(entityId: entityId, named))))
        }
    }

    private static func failure(of result: Result<HADashboardValue, DashboardPanelError>) -> DashboardPanelError? {
        if case let .failure(failure) = result {
            return failure
        }
        return nil
    }
}

#Preview {
    NavigationStack {
        MatterLockUserEditPage(
            host: DashboardIntegrationsPreviewFixtures.host(),
            entityId: "lock.front_door",
            lock: MatterLockInfo(supportsUserManagement: true, supportedCredentialTypes: [.pin]),
            user: nil,
            onSaved: {}
        )
    }
}
