import HADashboardUIKit
import SwiftUI

/// Asks for a login for a container registry (`dialog-apps-registries`): the registry, the name
/// and the password, all of them needed. It stays open, with what went wrong, when the Supervisor
/// refuses it; the password lives only as long as the sheet.
struct AppRegistryAddSheet: View {
    @Environment(\.dashboardAppsStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    /// Adds the login. What the server said went wrong, `nil` once it is added.
    let onAdd: (ContainerRegistryLogin) async -> String?
    @State private var login = ContainerRegistryLogin()
    @State private var isAdding = false
    @State private var error: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                    if let error {
                        HAAlertView(title: strings.registriesFailedToAdd, alertType: .error) {
                            Text(error)
                        }
                    }
                    HAInput(
                        label: strings.registriesRegistry,
                        text: $login.host,
                        isRequired: true,
                        keepsCase: true,
                        isDisabled: isAdding
                    )
                    HAInput(
                        label: strings.registriesUsername,
                        text: $login.username,
                        isRequired: true,
                        keepsCase: true,
                        isDisabled: isAdding
                    )
                    HAInput(
                        label: strings.registriesPassword,
                        text: $login.password,
                        isRequired: true,
                        type: .password,
                        isDisabled: isAdding
                    )
                }
                .padding(DesignSystem.Spaces.two)
            }
            .navigationTitle(strings.registriesAddTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton()
                }
                ToolbarItem(placement: .confirmationAction) {
                    if isAdding {
                        ProgressView()
                    } else {
                        Button(strings.registriesAdd) {
                            Task {
                                await add()
                            }
                        }
                        .disabled(!login.isComplete)
                    }
                }
            }
        }
        .haSoftTopEdge()
        // `preventScrimClose`: what was typed is not lost to a swipe.
        .interactiveDismissDisabled(isAdding || login != ContainerRegistryLogin())
    }

    private func add() async {
        isAdding = true
        error = await onAdd(login)
        isAdding = false
        if error == nil {
            dismiss()
        }
    }
}

#Preview {
    Color.clear.sheet(isPresented: .constant(true)) {
        AppRegistryAddSheet { _ in "Could not log in" }
    }
}
