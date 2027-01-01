import HADashboardUIKit
import SwiftUI

/// What an app's page asks before it uninstalls the app (the confirmation of `_uninstallClicked`):
/// what is deleted with it, and whether its configuration folder goes too.
struct AppUninstallSheet: View {
    @Environment(\.dashboardAppsStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    let name: String
    let onUninstall: (_ removesConfiguration: Bool) -> Void
    @State private var removesConfiguration = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.three) {
                    Text(strings.dashboardUninstallDialogText(name))
                        .haFont(.system(size: 16))
                        .fixedSize(horizontal: false, vertical: true)
                    HASwitchField(label: strings.dashboardUninstallDialogRemoveConfig, isOn: $removesConfiguration)
                    Button(strings.dashboardUninstallDialogUninstall, role: .destructive) {
                        dismiss()
                        onUninstall(removesConfiguration)
                    }
                    .buttonStyle(.haCompact(.danger, appearance: .filled))
                    .frame(maxWidth: .infinity, alignment: .trailing)
                }
                .padding(DesignSystem.Spaces.two)
            }
            .navigationTitle(strings.dashboardUninstallDialogTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton()
                }
            }
        }
        .haSoftTopEdge()
        .presentationDetents([.medium])
    }
}

#Preview {
    Color.clear.sheet(isPresented: .constant(true)) {
        AppUninstallSheet(name: "Mosquitto broker") { _ in }
    }
}
