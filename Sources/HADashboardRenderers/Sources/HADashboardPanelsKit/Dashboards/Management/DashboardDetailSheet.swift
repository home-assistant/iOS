import HADashboardUIKit
import SwiftUI

/// A dashboard's details (`dialog-lovelace-dashboard-detail`) in a sheet: its title, its icon, the
/// address of a new one, whether only administrators see it and whether it is in the sidebar. A new
/// dashboard's address follows its title until it is typed. A dashboard written in YAML is only
/// told about.
struct DashboardDetailSheet<Host: DashboardDashboardsHost>: View {
    @Environment(\.dashboardsStrings) private var allStrings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var host: Host
    let request: DashboardDetailRequest
    /// The addresses a new dashboard cannot take.
    let taken: Set<String>
    /// Deletes the dashboard, once the sheet has asked.
    let onDelete: (ManagedDashboard) async -> Void
    /// Says the dashboards changed.
    let onChange: () async -> Void

    @State private var draft = DashboardDraft()
    @State private var original = DashboardDraft()
    @State private var hasStarted = false
    @State private var isSubmitting = false
    @State private var isConfirmingDelete = false
    @State private var error: String?
    /// The dashboard made by an attempt whose configuration was not saved: trying again changes it
    /// rather than making another.
    @State private var created: HADashboardValue?

    private var strings: DashboardsManagementStrings {
        allStrings.management
    }

    private var isYAML: Bool {
        request.dashboard?.mode == .yaml
    }

    private var canSubmit: Bool {
        draft.isTitleValid && !draft.isURLPathRefused && !isSubmitting && draft != original
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.three) {
                    if isYAML {
                        Text(strings.cantEditYAML)
                    } else {
                        if let error {
                            HAAlertView(error, alertType: .error)
                        }
                        DashboardFormView(
                            fields: fields,
                            data: data,
                            errors: draft.isURLPathRefused ? ["url_path": strings.urlError] : [:],
                            isDisabled: isSubmitting,
                            label: { field, _ in label(field.name) },
                            helper: { field, _ in
                                field.name == "require_admin" && field.isDisabled ? strings.requireAdminHelper : nil
                            }
                        )
                        if let dashboard = request.dashboard, dashboard.mode == .storage {
                            Button(strings.delete, role: .destructive) {
                                isConfirmingDelete = true
                            }
                            .buttonStyle(.secondaryNegativeButton)
                            .disabled(isSubmitting)
                            .confirmationDialog(
                                strings.confirmDeleteTitle(strings.title(of: dashboard)),
                                isPresented: $isConfirmingDelete,
                                titleVisibility: .visible
                            ) {
                                Button(allStrings.common.delete, role: .destructive) {
                                    Task {
                                        await onDelete(dashboard)
                                    }
                                }
                                Button(allStrings.common.cancel, role: .cancel) {}
                            } message: {
                                Text(strings.confirmDeleteText)
                            }
                        }
                    }
                }
                .padding(DesignSystem.Spaces.two)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .interactiveDismissDisabled(draft != original)
            .toolbar {
                if isYAML {
                    ToolbarItem(placement: .cancellationAction) {
                        CloseButton()
                    }
                } else {
                    ToolbarItem(placement: .cancellationAction) {
                        DashboardDismissButton(isNew: request.dashboard == nil, cancelTitle: allStrings.common.cancel)
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        if isSubmitting {
                            ProgressView()
                        } else {
                            Button(request.dashboard == nil ? strings.create : strings.update) {
                                Task {
                                    await submit()
                                }
                            }
                            .disabled(!canSubmit)
                        }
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
            if let dashboard = request.dashboard {
                draft = DashboardDraft(dashboard)
                original = draft
            } else {
                draft = DashboardDraft(
                    suggestedTitle: request.suggestedTitle,
                    suggestedIcon: request.suggestedIcon,
                    taken: taken
                )
            }
        }
    }

    private var title: String {
        guard request.dashboard != nil else {
            return strings.newDashboard
        }
        return draft.title.isEmpty ? strings.editDashboard : draft.title
    }

    /// The dialog's schema: the address only for a new dashboard, and "admin-only" held off for
    /// the dashboard everyone opens on.
    private var fields: [HADashboardFormField] {
        var fields = [
            HADashboardFormField(name: "title", kind: .selector(.text(HADashboardTextSelector())), isRequired: true),
            HADashboardFormField(name: "icon", kind: .selector(.icon(placeholder: nil))),
        ]
        if request.dashboard == nil {
            fields.append(HADashboardFormField(
                name: "url_path",
                kind: .selector(.text(HADashboardTextSelector())),
                isRequired: true,
                isDisabled: created != nil
            ))
        }
        fields.append(HADashboardFormField(
            name: "require_admin",
            kind: .selector(.boolean),
            isRequired: true,
            isDisabled: request.dashboard?.isDefault == true && !draft.requiresAdmin
        ))
        fields.append(HADashboardFormField(name: "show_in_sidebar", kind: .selector(.boolean), isRequired: true))
        return fields
    }

    private func label(_ name: String) -> String {
        switch name {
        case "title": strings.title
        case "icon": strings.icon
        case "url_path": strings.url
        case "require_admin": strings.requireAdmin
        case "show_in_sidebar": strings.showInSidebar
        default: name
        }
    }

    /// The draft as the form's values, and back: a title that changes fills in the address.
    private var data: Binding<[String: HADashboardValue]> {
        Binding(
            get: {
                [
                    "title": .string(draft.title),
                    "icon": .string(draft.icon),
                    "url_path": .string(draft.urlPath),
                    "require_admin": .bool(draft.requiresAdmin),
                    "show_in_sidebar": .bool(draft.showsInSidebar),
                ]
            },
            set: { values in
                error = nil
                let urlPath = values["url_path"]?.stringValue ?? ""
                if urlPath != draft.urlPath {
                    draft.setURLPath(urlPath)
                }
                let title = values["title"]?.stringValue ?? ""
                if title != draft.title {
                    draft.setTitle(title, taken: request.dashboard == nil ? taken : nil)
                }
                draft.icon = values["icon"]?.stringValue ?? ""
                draft.requiresAdmin = values["require_admin"]?.boolValue ?? false
                draft.showsInSidebar = values["show_in_sidebar"]?.boolValue ?? true
            }
        )
    }

    /// `_updateDashboard`: the dashboard is changed, or made and then given what it starts with.
    private func submit() async {
        isSubmitting = true
        defer { isSubmitting = false }
        let result: Result<HADashboardValue, DashboardPanelError>
        let createdId = created?["id"]?.stringValue
        if let id = request.dashboard?.dashboardId ?? createdId {
            result = await host.dashboards(.updateDashboard(id: id, draft))
        } else {
            result = await host.dashboards(.createDashboard(draft))
        }
        switch result {
        case let .success(answer):
            if request.dashboard == nil, let config = request.config {
                // Its address was given when it was made, and stays.
                let made = created ?? answer
                created = made
                let urlPath = made["url_path"]?.stringValue ?? draft.urlPath
                draft.setURLPath(urlPath)
                let stored = request.duplicateOf.map {
                    DashboardLinkReplacer.replaceLinks(in: config, from: $0, to: urlPath)
                } ?? config
                if case let .failure(failure) = await host.dashboards(
                    .saveDashboardConfig(urlPath: urlPath, config: stored)
                ) {
                    await onChange()
                    error = failure.message ?? allStrings.common.unknownError
                    return
                }
            }
            await onChange()
            dismiss()
        case let .failure(failure):
            error = failure.message ?? allStrings.common.unknownError
        }
    }
}

#Preview {
    let host = DashboardPanelsPreviewHost()
    return DashboardDetailSheet(
        host: host,
        request: DashboardDetailRequest(option: .map, config: [:], mapTitle: "Map"),
        taken: ["map"],
        onDelete: { _ in },
        onChange: {}
    )
    .environmentObject(host.context)
}
