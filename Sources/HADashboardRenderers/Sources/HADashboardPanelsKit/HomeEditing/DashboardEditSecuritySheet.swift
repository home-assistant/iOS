import HADashboardUIKit
import SwiftUI

/// The security summary's editor (`dialog-edit-security`) in a sheet, its two sections one under
/// the other: the favourite entities pinned to the top of the page, and the entities that alert,
/// each with how serious it is. Both are dragged into their order. "Save" waits for a change and
/// stores the lists that changed under `security` for everyone, as the frontend does.
public struct DashboardEditSecuritySheet<Host: DashboardHomeEditingHost>: View {
    @Environment(\.homeEditingStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    @State private var editor: SecurityEditor?
    @State private var error: String?
    @State private var isSaving = false
    private let onSaved: () -> Void

    /// - Parameter onSaved: The server took the change.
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
            .navigationTitle(strings.securityEditorTitle)
            .navigationBarTitleDisplayMode(.inline)
            .interactiveDismissDisabled(isSaving || editor?.isDirty == true)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(strings.cancel) {
                        dismiss()
                    }
                    .disabled(isSaving)
                }
                ToolbarItem(placement: .confirmationAction) {
                    if isSaving {
                        ProgressView()
                    } else {
                        Button(strings.save) {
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

    private func list(_ editor: SecurityEditor) -> some View {
        let hass = host.context.hass
        return HAInsetList {
            if let error {
                Section {
                    HAAlertView(error, alertType: .error)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }
            }
            Section {
                ForEach(Array(editor.favoriteEntities.enumerated()), id: \.element) { index, entityId in
                    row(entityId) {
                        iconButton(.deleteIcon, label: "\(strings.delete) \(name(of: entityId))") {
                            self.editor?.removeFavorite(at: index)
                        }
                    }
                }
                .onMove { source, destination in
                    self.editor?.moveFavorites(fromOffsets: source, toOffset: destination)
                }
                HAPickerField(
                    label: strings.addFavoriteEntity,
                    value: nil,
                    items: items(SecurityEditor.favoriteCandidates(in: hass), excluding: editor.favoriteEntities),
                    placeholder: strings.addFavoriteEntity,
                    placeholderIcon: .plusIcon
                ) { entityId in
                    self.editor?.addFavorite(entityId ?? "")
                }
            } header: {
                header(strings.favoriteEntities, strings.securityFavoriteEntitiesDescription)
            }
            Section {
                ForEach(editor.alerts, id: \.alert.entity) { item in
                    row(item.alert.entity) {
                        HAControlSelectMenu(
                            label: strings.securitySeverityLabel,
                            options: [
                                HAControlSelectOption(
                                    id: SecurityAlertSeverity.alert.rawValue,
                                    label: strings.securitySeverityAlert
                                ),
                                HAControlSelectOption(
                                    id: SecurityAlertSeverity.warning.rawValue,
                                    label: strings.securitySeverityWarning
                                ),
                            ],
                            selection: Binding(
                                get: { item.alert.resolvedSeverity(in: hass).rawValue },
                                set: { chosen in
                                    if let severity = chosen.flatMap(SecurityAlertSeverity.init(rawValue:)) {
                                        self.editor?.setSeverity(severity, at: item.index)
                                    }
                                }
                            ),
                            hidesLabel: true,
                            showsArrow: true
                        )
                        .fixedSize()
                        iconButton(.deleteIcon, label: "\(strings.delete) \(name(of: item.alert.entity))") {
                            self.editor?.removeAlert(at: item.index)
                        }
                    }
                }
                .onMove { source, destination in
                    self.editor?.moveAlerts(fromOffsets: source, toOffset: destination)
                }
                HAPickerField(
                    label: strings.securityAddAlertEntity,
                    value: nil,
                    items: items(SecurityEditor.alertCandidates(in: hass), excluding: editor.alertEntityIds),
                    placeholder: strings.securityAddAlertEntity,
                    placeholderIcon: .plusIcon
                ) { entityId in
                    self.editor?.addAlert(entityId ?? "")
                }
            } header: {
                header(strings.securityActiveAlertEntities, strings.securityActiveAlertEntitiesDescription)
            } footer: {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                    Text(strings.securityActiveAlertEntitiesHome)
                    severity(strings.securitySeverityAlert, strings.securitySeverityAlertDescription)
                    severity(strings.securitySeverityWarning, strings.securitySeverityWarningDescription)
                }
            }
        }
        .environment(\.editMode, .constant(.active))
        .disabled(isSaving)
    }

    private func severity(_ name: String, _ description: String) -> some View {
        DashboardNamedDescription(name: name, description: description, weight: .medium, separator: ": ")
    }

    private func header(_ title: String, _ description: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .haFont(.headline)
                .haTextStyle(.primary)
            Text(description)
                .haFont(.footnote)
        }
        .textCase(nil)
    }

    private func name(of entityId: String) -> String {
        let entity = host.context.states.snapshot.all.first { $0.entityId == entityId }
        return entity.map { host.context.presenter.name(entityId: entityId, entity: $0) } ?? entityId
    }

    private func row(_ entityId: String, @ViewBuilder trailing: () -> some View) -> some View {
        let entity = host.context.states.snapshot.all.first { $0.entityId == entityId }
        return HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
            MaterialDesignIconsImage(
                icon: entity.map { host.context.presenter.icon(entityId: entityId, entity: $0) } ?? .shapeIcon,
                size: 24
            )
            .foregroundStyle(Color.haOnNeutralQuiet)
            // The row is called by its name, not by its icon.
            .accessibilityHidden(true)
            Text(name(of: entityId))
                .lineLimit(1)
            Spacer(minLength: DesignSystem.Spaces.one)
            trailing()
        }
    }

    private func iconButton(_ icon: MaterialDesignIcons, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            MaterialDesignIconsImage(icon: icon, size: 24)
                .foregroundStyle(Color.haOnNeutralQuiet)
                .frame(width: 40, height: 40)
        }
        .buttonStyle(.haBorderless)
        .accessibilityLabel(label)
    }

    /// Entities as the picker lists them: by name, with their id to find them by.
    private func items(_ entityIds: [String], excluding taken: [String]) -> [HAPickerItem] {
        let context = host.context
        let states = Dictionary(
            context.states.snapshot.all.map { ($0.entityId, $0) },
            uniquingKeysWith: { first, _ in first }
        )
        return entityIds
            .filter { !taken.contains($0) }
            .compactMap { entityId in
                states[entityId].map { entity in
                    HAPickerItem(
                        id: entityId,
                        primary: context.presenter.name(entityId: entityId, entity: entity),
                        secondary: entityId,
                        icon: context.presenter.icon(entityId: entityId, entity: entity)
                    )
                }
            }
            .sorted { $0.primary.localizedStandardCompare($1.primary) == .orderedAscending }
    }

    private func load() async {
        switch await host.homeEditing(.systemData(.security)) {
        case let .success(security):
            editor = SecurityEditor(config: security["value"])
        case .failure:
            error = strings.securityLoadFailed
        }
    }

    private func save() async {
        guard let editor else {
            return
        }
        isSaving = true
        defer { isSaving = false }
        switch await host.homeEditing(.saveSystemData(.security, editor.savedConfig)) {
        case .success:
            onSaved()
            dismiss()
        case .failure:
            error = strings.securitySaveFailed
        }
    }
}

#Preview {
    DashboardEditSecuritySheet(host: DashboardPanelsPreviewHost())
}
