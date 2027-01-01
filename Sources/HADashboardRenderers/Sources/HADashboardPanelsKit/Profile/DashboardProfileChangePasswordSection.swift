import HADashboardUIKit
import SwiftUI

/// The profile's change password card (`ha-change-password-card`): the current password, then the
/// new one twice. Once it is changed, it offers to log out every device.
struct DashboardProfileChangePasswordSection: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @State private var current = ""
    @State private var new = ""
    @State private var confirmation = ""
    @State private var isChanging = false
    @State private var error: String?
    @State private var status: String?
    @State private var isOfferingLogOut = false

    /// Whether the sessions were read, without which the frontend does not offer to log them out.
    let canLogOutEverywhere: Bool
    /// Changes the password. The error to say when it failed.
    let onChange: (_ current: String, _ new: String) async -> DashboardPanelError?
    let onLogOutEverywhere: () async -> Void

    var body: some View {
        Section {
            if let error {
                Label(error, systemSymbol: .exclamationmarkCircleFill)
                    .foregroundStyle(Color.haErrorColor)
            }
            if let status {
                Label(status, systemSymbol: .checkmarkCircleFill)
                    .foregroundStyle(Color.haSuccessColor)
            }
            SecureField(strings.profileChangePasswordCurrent, text: $current)
                .textContentType(.password)
                .onSubmit { Task { await change() } }
            if !current.isEmpty {
                SecureField(strings.profileChangePasswordNew, text: $new)
                    .textContentType(.newPassword)
                    .onSubmit { Task { await change() } }
                SecureField(strings.profileChangePasswordConfirm, text: $confirmation)
                    .textContentType(.newPassword)
                    .onSubmit { Task { await change() } }
            }
            Button {
                Task {
                    await change()
                }
            } label: {
                HStack {
                    Text(strings.profileChangePasswordSubmit)
                    if isChanging {
                        Spacer()
                        ProgressView()
                    }
                }
            }
            .disabled(confirmation.isEmpty || isChanging)
            .confirmationDialog(
                strings.profileChangePasswordLogOutAll,
                isPresented: $isOfferingLogOut,
                titleVisibility: .visible
            ) {
                Button(strings.profileYes, role: .destructive) {
                    Task {
                        await onLogOutEverywhere()
                    }
                }
                Button(strings.profileNo, role: .cancel) {}
            } message: {
                Text(strings.profileChangePasswordLogOutAllText)
            }
        } header: {
            Text(strings.profileChangePassword)
        }
    }

    /// `_changePassword`: the new password twice, and different from the old one.
    private func change() async {
        status = nil
        guard !current.isEmpty, !new.isEmpty, !confirmation.isEmpty, !isChanging else {
            return
        }
        guard new == confirmation else {
            error = strings.profileChangePasswordMismatch
            return
        }
        guard current != new else {
            error = strings.profileChangePasswordNewIsOld
            return
        }
        isChanging = true
        error = nil
        let failure = await onChange(current, new)
        isChanging = false
        if let failure {
            error = failure.message ?? strings.errorLabel
            return
        }
        status = strings.profileChangePasswordSuccess
        current = ""
        new = ""
        confirmation = ""
        if canLogOutEverywhere {
            isOfferingLogOut = true
        }
    }
}

#Preview {
    NavigationStack {
        List {
            DashboardProfileChangePasswordSection(
                canLogOutEverywhere: true,
                onChange: { _, _ in nil },
                onLogOutEverywhere: {}
            )
        }
        .listStyle(.insetGrouped)
    }
}
