import HADashboardUIKit
import SwiftUI

/// One multi-factor authentication module (`ha-mfa-modules-card`): its name and id, and a button
/// that sets it up or, after the frontend's confirmation, disables it.
struct DashboardProfileMFARow: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @State private var isConfirmingDisable = false

    let module: ProfileMFAModule
    /// Setting a module up is a flow of its own, with no native version yet.
    let onEnable: () -> Void
    let onDisable: () async -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                Text(module.name)
                Text(module.id)
                    .haFont(.footnote)
                    .haTextStyle(.secondary)
            }
            Spacer(minLength: DesignSystem.Spaces.one)
            if module.isEnabled {
                Button(strings.profileDisable) {
                    isConfirmingDisable = true
                }
                .buttonStyle(.haBorderless)
                .confirmationDialog(
                    strings.profileMFAConfirmDisable(module.name),
                    isPresented: $isConfirmingDisable,
                    titleVisibility: .visible
                ) {
                    Button(strings.profileDisable, role: .destructive) {
                        Task {
                            await onDisable()
                        }
                    }
                    Button(strings.cancelLabel, role: .cancel) {}
                }
            } else {
                Button(strings.profileMFAEnable, action: onEnable)
                    .buttonStyle(.haBorderless)
            }
        }
        .haThemedFont()
    }
}

#Preview {
    NavigationStack {
        List {
            DashboardProfileMFARow(
                module: ProfileMFAModule(id: "totp", name: "Authenticator app", isEnabled: false),
                onEnable: {},
                onDisable: {}
            )
            DashboardProfileMFARow(
                module: ProfileMFAModule(id: "notify", name: "Notify", isEnabled: true),
                onEnable: {},
                onDisable: {}
            )
        }
    }
}
