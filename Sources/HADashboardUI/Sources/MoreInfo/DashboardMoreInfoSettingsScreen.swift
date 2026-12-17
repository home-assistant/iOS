import HAKit
import SwiftUI

/// The settings of an entity: what it is called, its icon, its id, where it is, and whether it
/// is enabled and shown. The app's side of the frontend's `ha-more-info-settings`, drawn as the
/// frontend draws it: its fields in a column over a bar with Delete and Update.
///
/// These are the settings every entity has. What an integration or a kind of entity adds to them
/// (the unit of a sensor, what a switch is shown as) is not here yet, and labels and voice
/// assistants say that they have no native version.
struct DashboardMoreInfoSettingsScreen: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dismiss) private var dismiss
    @State private var original: EntitySettingsDraft?
    @State private var draft: EntitySettingsDraft?
    @State private var isLoading = true
    @State private var isSaving = false
    @State private var failure: String?
    /// Whether the entity has an area of its own, rather than being where its device is.
    @State private var hasOwnArea = false
    @State private var hasCopiedEntityId = false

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
        .background(Color.haCardBackground.ignoresSafeArea())
        .navigationTitle(context.strings.moreInfoSettings)
        .navigationBarTitleDisplayMode(.inline)
        .task(id: entityId) {
            let start = ContinuousClock.now
            let entry = await context.loadEntitySettings(entityId)
            await DashboardPushTransition.settle(since: start)
            original = entry.map(EntitySettingsDraft.init(entry:))
            draft = original
            hasOwnArea = original?.areaId != nil
            isLoading = false
        }
        .task(id: hasCopiedEntityId) {
            guard hasCopiedEntityId else { return }
            try? await Task.sleep(for: .seconds(4))
            hasCopiedEntityId = false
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
        let entity = context.states.entity(entityId)
        let device = context.hass.entities[entityId]?.deviceId.flatMap { context.hass.devices[$0] }
        let deviceArea = device.flatMap(context.hass.areaId(of:)).flatMap { context.hass.area($0)?.name }
        return ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                if entity == nil {
                    HAAlertView(context.strings.settingsEntityUnavailable, alertType: .warning)
                }
                HAInput(
                    label: context.strings.settingsName,
                    text: binding.name,
                    placeholder: context.presenter.name(entityId: entityId, entity: entity)
                ) {
                    if !binding.wrappedValue.name.isEmpty {
                        fieldButton(.restoreIcon, label: context.strings.settingsRestoreName) {
                            binding.wrappedValue.name = ""
                        }
                    }
                }
                HAInput(
                    label: context.strings.settingsIcon,
                    text: binding.icon,
                    placeholder: "mdi:",
                    keepsCase: true,
                    start: {
                        MaterialDesignIconsImage(
                            icon: context.presenter.icon(
                                entityId: entityId,
                                entity: entity,
                                override: binding.wrappedValue.icon.isEmpty ? nil : binding.wrappedValue.icon
                            ),
                            size: 24
                        )
                    },
                    end: { EmptyView() }
                )
                HAInput(
                    label: context.strings.settingsEntityId,
                    text: binding.objectId,
                    prefix: binding.wrappedValue.domainPrefix,
                    isRequired: true,
                    keepsCase: true
                ) {
                    fieldButton(
                        hasCopiedEntityId ? .checkIcon : .contentCopyIcon,
                        label: context.strings.settingsCopyEntityId
                    ) {
                        UIPasteboard.general.string = binding.wrappedValue.entityId
                        hasCopiedEntityId = true
                    }
                }
                .padding(.bottom, DesignSystem.Spaces.two)
                // Labels have no native version yet: the field says so.
                HAFormFieldBox {
                    Button {
                        context.perform(.unavailable(.labels))
                    } label: {
                        HStack(spacing: DesignSystem.Spaces.one) {
                            MaterialDesignIconsImage(icon: .playlistPlusIcon, size: 20)
                            Text(context.strings.settingsAddLabel)
                                .font(.system(size: 14, weight: .medium))
                        }
                        .foregroundStyle(Color.haPrimary)
                        .padding(.horizontal, DesignSystem.Spaces.oneAndHalf)
                        .frame(height: 32)
                        .background(Color.haPrimaryNormalFill)
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
                Button {
                    context.perform(.unavailable(.voiceAssistants))
                } label: {
                    HStack(spacing: DesignSystem.Spaces.two) {
                        HAListItemText(
                            headline: context.strings.settingsVoiceAssistants,
                            supportingText: context.strings.settingsVoiceAssistantsDescription,
                            wrapsSupportingText: true
                        )
                        .frame(maxWidth: .infinity, alignment: .leading)
                        MaterialDesignIconsImage(icon: .chevronRightIcon, size: 24)
                            .foregroundStyle(Color(uiColor: .label))
                    }
                    .padding(.vertical, DesignSystem.Spaces.oneAndHalf)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                if !original.canChangeEnabled {
                    HAAlertView(context.strings.settingsDisabledBy(original.disabledBy ?? ""), alertType: .warning)
                }
                HAListItemSwitch(
                    headline: context.strings.settingsEnabled,
                    supportingText: context.strings.settingsEnabledDescription,
                    isOn: binding.isEnabled
                )
                .disabled(!original.canChangeEnabled)
                HAListItemSwitch(
                    headline: context.strings.settingsVisible,
                    supportingText: context.strings.settingsVisibleDescription,
                    isOn: binding.isVisible
                )
                .disabled(!binding.wrappedValue.isEnabled)
                if device != nil {
                    HAListItemSwitch(
                        headline: deviceArea.map { "\(context.strings.settingsUseDeviceArea) (\($0))" }
                            ?? context.strings.settingsUseDeviceArea,
                        supportingText: context.strings.settingsUseDeviceAreaDescription,
                        isOn: Binding(
                            get: { !hasOwnArea },
                            set: { usesDeviceArea in
                                hasOwnArea = !usesDeviceArea
                                if usesDeviceArea {
                                    binding.wrappedValue.areaId = nil
                                }
                            }
                        )
                    )
                }
                if device == nil || hasOwnArea {
                    HASelect(
                        label: context.strings.settingsArea,
                        options: [HASelectOption(id: "", title: context.strings.detailsNone)]
                            + context.hass.areas.map { HASelectOption(id: $0.areaId, title: $0.name) },
                        selection: Binding(
                            get: { binding.wrappedValue.areaId ?? "" },
                            set: { binding.wrappedValue.areaId = $0.isEmpty ? nil : $0 }
                        ),
                        icon: .textureBoxIcon
                    )
                }
            }
            // `.container` in the frontend: `--ha-space-2` over, `--ha-space-6` beside, `--ha-space-5` under.
            .padding(.top, DesignSystem.Spaces.one)
            .padding(.horizontal, DesignSystem.Spaces.three)
            .padding(.bottom, DesignSystem.Spaces.two + DesignSystem.Spaces.half)
        }
        .scrollDismissesKeyboard(.interactively)
        .disabled(isSaving)
        .safeAreaInset(edge: .bottom, spacing: .zero) {
            DashboardMoreInfoSettingsButtons(
                entityName: context.presenter.name(entityId: entityId, entity: entity),
                // The frontend only lets go of an entity its integration no longer provides.
                canDelete: entity?.attributes.dictionary["restored"] as? Bool == true,
                canUpdate: !changes.isEmpty,
                isSaving: isSaving,
                onDelete: delete,
                onUpdate: { save(changes) }
            )
        }
    }

    /// An icon button at the end of a field, acting on its value.
    private func fieldButton(
        _ icon: MaterialDesignIcons,
        label: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            MaterialDesignIconsImage(icon: icon, size: 24)
                .frame(width: 40, height: 40)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .haHapticOnTap()
        .accessibilityLabel(label)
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

    private func delete() {
        isSaving = true
        Task {
            let error = await context.removeEntity(entityId)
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
