import HADashboardUIKit
import SwiftUI

/// A built-in panel's details (`dialog-panel-detail`) in a sheet: its title, icon, whether only
/// administrators see it and whether it is in the sidebar. Only what changed is sent, and the menu
/// puts everything back to what the server gives the panel.
struct DashboardPanelDetailSheet<Host: DashboardDashboardsHost>: View {
    @Environment(\.dashboardsStrings) private var allStrings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var host: Host
    let dashboard: ManagedDashboard
    /// The panel's name as the list shows it, which is what the dialog opens on.
    let title: String
    /// Says the panels changed.
    let onChange: () async -> Void

    @State private var draft = DashboardDraft()
    @State private var original = DashboardDraft()
    @State private var hasStarted = false
    @State private var isSubmitting = false
    @State private var error: String?

    private var strings: DashboardsManagementStrings {
        allStrings.management
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.three) {
                    if let error {
                        HAAlertView(error, alertType: .error)
                    }
                    DashboardFormView(
                        fields: fields,
                        data: data,
                        isDisabled: isSubmitting,
                        label: { field, _ in label(field.name) },
                        helper: { field, _ in
                            field.name == "require_admin" && field.isDisabled ? strings.requireAdminHelper : nil
                        }
                    )
                }
                .padding(DesignSystem.Spaces.two)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .navigationTitle(strings.editPanel)
            .navigationBarTitleDisplayMode(.inline)
            .interactiveDismissDisabled(draft != original)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(allStrings.common.cancel) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Button {
                            Task {
                                await send(.reset)
                            }
                        } label: {
                            Label(strings.resetToDefault, systemSymbol: .arrowCounterclockwise)
                        }
                    } label: {
                        Label(allStrings.common.menu, systemSymbol: .ellipsisCircle)
                    }
                    .disabled(isSubmitting)
                }
                ToolbarItem(placement: .confirmationAction) {
                    if isSubmitting {
                        ProgressView()
                    } else {
                        Button(strings.update) {
                            Task {
                                await send(PanelUpdates(from: original, to: draft))
                            }
                        }
                        .disabled(!draft.isTitleValid || draft == original)
                    }
                }
            }
        }
        .haSoftTopEdge()
        .onAppear {
            guard !hasStarted else {
                return
            }
            hasStarted = true
            draft = DashboardDraft(dashboard)
            draft.title = title
            original = draft
        }
    }

    private var fields: [HADashboardFormField] {
        [
            HADashboardFormField(name: "title", kind: .selector(.text(HADashboardTextSelector())), isRequired: true),
            HADashboardFormField(name: "icon", kind: .selector(.icon(placeholder: nil))),
            HADashboardFormField(
                name: "require_admin",
                kind: .selector(.boolean),
                isRequired: true,
                isDisabled: dashboard.isDefault && !draft.requiresAdmin
            ),
            HADashboardFormField(name: "show_in_sidebar", kind: .selector(.boolean), isRequired: true),
        ]
    }

    private func label(_ name: String) -> String {
        switch name {
        case "title": strings.title
        case "icon": strings.icon
        case "require_admin": strings.requireAdmin
        case "show_in_sidebar": strings.showInSidebar
        default: name
        }
    }

    private var data: Binding<[String: HADashboardValue]> {
        Binding(
            get: {
                [
                    "title": .string(draft.title),
                    "icon": .string(draft.icon),
                    "require_admin": .bool(draft.requiresAdmin),
                    "show_in_sidebar": .bool(draft.showsInSidebar),
                ]
            },
            set: { values in
                error = nil
                draft.title = values["title"]?.stringValue ?? ""
                draft.icon = values["icon"]?.stringValue ?? ""
                draft.requiresAdmin = values["require_admin"]?.boolValue ?? false
                draft.showsInSidebar = values["show_in_sidebar"]?.boolValue ?? false
            }
        )
    }

    private func send(_ updates: PanelUpdates) async {
        guard !updates.isEmpty else {
            dismiss()
            return
        }
        isSubmitting = true
        defer { isSubmitting = false }
        switch await host.dashboards(.updatePanel(urlPath: dashboard.urlPath, updates)) {
        case .success:
            await onChange()
            dismiss()
        case let .failure(failure):
            error = failure.message ?? allStrings.common.unknownError
        }
    }
}

#Preview {
    let host = DashboardPanelsPreviewHost()
    return DashboardPanelDetailSheet(
        host: host,
        dashboard: ManagedDashboard(urlPath: "light", title: "light", icon: "mdi:lamps", kind: .builtIn),
        title: "Lights",
        onChange: {}
    )
    .environmentObject(host.context)
}
