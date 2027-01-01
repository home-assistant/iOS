import HADashboardUIKit
import SwiftUI

/// Customising the sidebar (`dialog-edit-sidebar`) in a sheet: the panels that show, dragged into
/// their order, each with a button that hides it, then the hidden ones, each with a button that
/// shows it again. The panel the user opens on says so and cannot be hidden. The menu puts
/// everything back after asking. What is saved is kept for the user and is the same on every
/// device.
public struct DashboardSidebarEditorSheet<Host: DashboardDashboardsHost>: View {
    @Environment(\.dashboardsStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    @State private var editor: SidebarEditor?
    @State private var error: String?
    @State private var isSaving = false
    @State private var isConfirmingReset = false
    private let onSaved: () -> Void

    /// - Parameter onSaved: the sidebar changed, for a host that draws one to read it again.
    public init(host: Host, onSaved: @escaping () -> Void = {}) {
        self.host = host
        self.onSaved = onSaved
    }

    public var body: some View {
        NavigationStack {
            Group {
                if let editor {
                    list(editor)
                } else if let error {
                    HAAlertView(error, alertType: .error)
                        .padding(DesignSystem.Spaces.two)
                        .frame(maxHeight: .infinity, alignment: .top)
                } else {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .navigationTitle(strings.profile.editSidebar)
            .navigationBarTitleDisplayMode(.inline)
            .interactiveDismissDisabled(editor?.isDirty == true)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(strings.common.cancel) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Button {
                            isConfirmingReset = true
                        } label: {
                            Label(strings.profile.resetToDefaults, systemSymbol: .arrowCounterclockwise)
                        }
                    } label: {
                        Label(strings.common.menu, systemSymbol: .ellipsisCircle)
                    }
                    .confirmationDialog(
                        strings.profile.resetConfirmation,
                        isPresented: $isConfirmingReset,
                        titleVisibility: .visible
                    ) {
                        Button(strings.common.reset, role: .destructive) {
                            Task {
                                await reset()
                            }
                        }
                        Button(strings.common.cancel, role: .cancel) {}
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    if isSaving {
                        ProgressView()
                    } else {
                        Button(strings.common.save) {
                            Task {
                                await save()
                            }
                        }
                        .disabled(editor?.isDirty != true)
                    }
                }
            }
        }
        .task {
            await load()
        }
    }

    private func list(_ editor: SidebarEditor) -> some View {
        HAInsetList {
            Section {
                ForEach(editor.visible) { panel in
                    row(panel, isHidden: false)
                }
                .onMove { source, destination in
                    self.editor?.move(fromOffsets: source, toOffset: destination)
                }
            } footer: {
                Text(strings.profile.editSubtitle)
            }
            if !editor.hidden.isEmpty {
                Section(strings.profile.hidden) {
                    ForEach(editor.hidden) { panel in
                        row(panel, isHidden: true)
                    }
                }
            }
            if let error {
                Section {
                    HAAlertView(error, alertType: .error)
                        .listRowInsets(EdgeInsets())
                }
            }
        }
        .environment(\.editMode, .constant(.active))
    }

    private func row(_ panel: SidebarPanel, isHidden: Bool) -> some View {
        let name = title(of: panel)
        return HStack {
            Label {
                Text(panel.isDefault ? "\(name) (\(strings.profile.defaultSuffix))" : name)
                    .haTextStyle(isHidden ? .secondary : .primary)
            } icon: {
                MaterialDesignIconsImage(
                    icon: MaterialDesignIcons(
                        serversideValueNamed: panel.icon ?? "mdi:view-dashboard",
                        fallback: .viewDashboardIcon
                    ),
                    size: 24
                )
                .haTextStyle(.secondary)
            }
            Spacer(minLength: DesignSystem.Spaces.one)
            if !panel.isDefault {
                Button {
                    editor?.toggle(panel)
                } label: {
                    MaterialDesignIconsImage(icon: isHidden ? .eyeOffIcon : .eyeIcon, size: 24)
                }
                .buttonStyle(.haBorderless)
                .accessibilityLabel(isHidden ? strings.profile.show(name) : strings.profile.hide(name))
            }
        }
    }

    /// `getPanelTitle`: the frontend's word for a built-in panel, a dashboard's own title.
    private func title(of panel: SidebarPanel) -> String {
        strings.management.panelTitle(panel.title) ?? panel.title ?? panel.urlPath
    }

    private func load() async {
        async let panelsAnswer = host.dashboards(.panels)
        async let sidebarAnswer = host.dashboards(.userData(.sidebar))
        async let userCoreAnswer = host.dashboards(.userData(.core))
        async let systemCoreAnswer = host.dashboards(.systemData(.core))
        let (panels, sidebar, userCore, systemCore) = await (
            panelsAnswer, sidebarAnswer, userCoreAnswer, systemCoreAnswer
        )
        switch (panels, sidebar) {
        case let (.success(panels), .success(sidebar)):
            editor = SidebarEditor(
                panels: panels,
                userData: sidebar["value"],
                defaultPanel: SidebarEditor.defaultPanel(
                    userCore: (try? userCore.get())?["value"],
                    systemCore: (try? systemCore.get())?["value"],
                    panels: panels
                )
            )
        case let (.failure(failure), _), let (_, .failure(failure)):
            error = failure.message ?? strings.common.failedToLoad
        }
    }

    private func save() async {
        guard let editor else {
            return
        }
        await store(editor.userData)
    }

    /// `_resetToDefaults`: nothing is kept any more, and the sheet closes.
    private func reset() async {
        await store(SidebarEditor.resetUserData)
    }

    private func store(_ value: HADashboardValue) async {
        isSaving = true
        defer { isSaving = false }
        switch await host.dashboards(.saveUserData(.sidebar, value)) {
        case .success:
            onSaved()
            dismiss()
        case let .failure(failure):
            error = failure.message ?? strings.common.unknownError
        }
    }
}

#Preview {
    DashboardSidebarEditorSheet(host: DashboardPanelsPreviewHost())
}
