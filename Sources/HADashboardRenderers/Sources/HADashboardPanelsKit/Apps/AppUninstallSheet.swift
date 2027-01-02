import HADashboardUIKit
import SwiftUI

/// What an app's page asks before it uninstalls the app (the confirmation of `_uninstallClicked`):
/// what is deleted with it, and whether its configuration folder goes too.
struct AppUninstallSheet: View {
    @Environment(\.haComponentStyle) private var style
    @Environment(\.dashboardAppsStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    let name: String
    let onUninstall: (_ removesConfiguration: Bool) -> Void
    @State private var removesConfiguration = false

    var body: some View {
        NavigationStack {
            HAFormPage {
                HAFormNote {
                    Text(strings.dashboardUninstallDialogText(name))
                        .haFont(.system(size: 16))
                        .fixedSize(horizontal: false, vertical: true)
                }
                HASwitchField(label: strings.dashboardUninstallDialogRemoveConfig, isOn: $removesConfiguration)
                if style.isPlatform {
                    Section {
                        HAFormButton(strings.dashboardUninstallDialogUninstall, role: .destructive, action: uninstall)
                    }
                } else {
                    Button(strings.dashboardUninstallDialogUninstall, role: .destructive, action: uninstall)
                        .buttonStyle(.haCompact(.danger, appearance: .filled))
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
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

    private func uninstall() {
        dismiss()
        onUninstall(removesConfiguration)
    }
}

#Preview {
    Color.clear.sheet(isPresented: .constant(true)) {
        AppUninstallSheet(name: "Mosquitto broker") { _ in }
    }
}
