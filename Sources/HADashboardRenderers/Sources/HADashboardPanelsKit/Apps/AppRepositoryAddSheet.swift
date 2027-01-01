import HADashboardUIKit
import SwiftUI

/// Asks for the address of a repository to add (the prompt of `_showAddRepositoryDialog`). It stays
/// open, with what went wrong, when the Supervisor refuses it.
struct AppRepositoryAddSheet: View {
    @Environment(\.dashboardAppsStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    /// Adds the repository. What the server said went wrong, `nil` once it is added.
    let onAdd: (_ url: String) async -> String?
    @State private var url = ""
    @State private var isAdding = false
    @State private var error: String?

    private var address: String {
        url.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                    if let error {
                        HAAlertView(alertType: .error) {
                            Text(error)
                        }
                    }
                    HAInput(label: strings.repositoriesUrl, text: $url, type: .url, isDisabled: isAdding)
                }
                .padding(DesignSystem.Spaces.two)
            }
            .navigationTitle(strings.repositoriesAddTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton()
                }
                ToolbarItem(placement: .confirmationAction) {
                    if isAdding {
                        ProgressView()
                    } else {
                        Button(strings.repositoriesAdd) {
                            Task {
                                await add()
                            }
                        }
                        .disabled(address.isEmpty)
                    }
                }
            }
        }
        .haSoftTopEdge()
        .interactiveDismissDisabled(isAdding)
        .presentationDetents([.medium])
    }

    private func add() async {
        isAdding = true
        error = await onAdd(address)
        isAdding = false
        if error == nil {
            dismiss()
        }
    }
}

#Preview {
    Color.clear.sheet(isPresented: .constant(true)) {
        AppRepositoryAddSheet { _ in "Not a valid repository" }
    }
}
