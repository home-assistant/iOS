import HAKit
import SwiftUI

/// The settings of an entity: what it is called, its icon, its id, where it is, and whether it
/// is enabled and shown. The app's side of the frontend's `ha-more-info-settings`, for the
/// settings every entity has; what an integration adds to them stays the frontend's.
struct DashboardMoreInfoSettingsScreen: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dismiss) private var dismiss
    @State private var original: EntitySettingsDraft?
    @State private var draft: EntitySettingsDraft?
    @State private var isLoading = true
    @State private var isSaving = false
    @State private var failure: String?

    let entityId: String

    var body: some View {
        Group {
            if let original {
                form(original: original)
            } else if isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                // An entity without a unique id has no entry in the registry to edit.
                HAEmptyStateView(icon: .cogOffOutlineIcon, heading: context.strings.settingsUnavailable)
            }
        }
        .navigationTitle(context.strings.moreInfoSettings)
        .navigationBarTitleDisplayMode(.inline)
        .task(id: entityId) {
            let start = ContinuousClock.now
            let entry = await context.loadEntitySettings(entityId)
            await DashboardPushTransition.settle(since: start)
            original = entry.map(EntitySettingsDraft.init(entry:))
            draft = original
            isLoading = false
        }
        .alert(
            context.strings.settingsFailed,
            isPresented: Binding(get: { failure != nil }, set: { if !$0 { failure = nil } }),
            presenting: failure
        ) { _ in
            Button(context.strings.ok, role: .cancel) {}
        } message: { message in
            Text(message)
        }
    }

    private func form(original: EntitySettingsDraft) -> some View {
        let binding = Binding(get: { draft ?? original }, set: { draft = $0 })
        let changes = binding.wrappedValue.changes(from: original)
        let deviceArea = context.hass.entities[entityId]?.deviceId
            .flatMap { context.hass.devices[$0] }
            .flatMap(context.hass.areaId(of:))
            .flatMap { context.hass.area($0)?.name }
        return Form {
            Section {
                LabeledContent(context.strings.settingsName) {
                    TextField(
                        context.presenter.name(entityId: entityId, entity: context.states.entity(entityId)),
                        text: binding.name
                    )
                    .multilineTextAlignment(.trailing)
                }
                LabeledContent(context.strings.settingsIcon) {
                    HStack(spacing: DesignSystem.Spaces.one) {
                        TextField("mdi:", text: binding.icon)
                            .multilineTextAlignment(.trailing)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                        MaterialDesignIconsImage(
                            icon: context.presenter.icon(
                                entityId: entityId,
                                entity: context.states.entity(entityId),
                                override: binding.wrappedValue.icon.isEmpty ? nil : binding.wrappedValue.icon
                            ),
                            size: 24
                        )
                        .foregroundStyle(Color.haPrimary)
                    }
                }
                LabeledContent(context.strings.settingsEntityId) {
                    TextField(original.entityId, text: binding.entityId)
                        .multilineTextAlignment(.trailing)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
                Picker(context.strings.settingsArea, selection: binding.areaId) {
                    Text(
                        deviceArea.map { "\(context.strings.settingsUseDeviceArea) (\($0))" }
                            ?? context.strings.detailsNone
                    )
                    .tag(String?.none)
                    ForEach(context.hass.areas, id: \.areaId) { area in
                        Text(area.name).tag(Optional(area.areaId))
                    }
                }
            }
            Section {
                Toggle(context.strings.settingsEnabled, isOn: binding.isEnabled)
                    .disabled(!original.canChangeEnabled)
                Toggle(context.strings.settingsVisible, isOn: binding.isVisible)
            } footer: {
                Text(
                    original.canChangeEnabled
                        ? context.strings.settingsEnabledDescription
                        : context.strings.settingsDisabledBy(original.disabledBy ?? "")
                )
            }
        }
        .disabled(isSaving)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button(context.strings.settingsUpdate) {
                    save(changes)
                }
                .disabled(changes.isEmpty || isSaving)
            }
        }
    }

    private func save(_ changes: [String: HADashboardValue]) {
        isSaving = true
        Task {
            let error = await context.saveEntitySettings(entityId, changes)
            isSaving = false
            if let error {
                failure = error
            } else {
                dismiss()
            }
        }
    }
}

#Preview {
    NavigationStack {
        DashboardMoreInfoSettingsScreen(entityId: "light.ceiling")
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
