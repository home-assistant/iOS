import HAKit
import SwiftUI

/// The settings of an entity: what it is called, its icon, its id, where it is, and whether it
/// is enabled and shown. The app's side of the frontend's `ha-more-info-settings`, drawn as the
/// frontend draws it: its fields in a column over a bar with Delete and Update.
///
/// Beside the settings every entity has, a kind of entity adds its own: what a cover or a binary
/// sensor is shown as, the unit and the precision of a sensor. The rules are the runtime's
/// ``EntitySettingsDraft``. Labels and voice assistants say that they have no native version.
public struct DashboardMoreInfoSettingsScreen: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dismiss) private var dismiss
    @Environment(\.haComponentStyle) private var style
    @Environment(\.dashboardConfigDestination) private var configDestination
    @State private var original: EntitySettingsDraft?
    @State private var draft: EntitySettingsDraft?
    @State private var isLoading = true
    @State private var isSaving = false
    @State private var failure: String?
    /// Whether the entity has an area of its own, rather than being where its device is.
    @State private var hasOwnArea = false
    @State private var hasCopiedEntityId = false
    /// The units the entity can be shown in, for what it measures.
    @State private var convertibleUnits: [String] = []

    /// The address of the page pushed over the settings, while one is.
    @State private var pushedAddress: String?

    let entityId: String

    /// The settings of an entity, read from the context's `loadEntitySettings`. Pushed on a stack:
    /// saving or deleting goes back.
    public init(entityId: String) {
        self.entityId = entityId
    }

    /// Opens a page of the server's settings about the entity (its labels, what it is to the
    /// voice assistants): pushed from this screen itself when the host draws the page, so going
    /// back returns here whatever stack the screen is on (the details' or a list's), and asked of
    /// the host as a navigation otherwise.
    private var pageLink: DashboardMoreInfoPageLink {
        DashboardMoreInfoPageLink(entityId: entityId, context: context, destination: configDestination) {
            pushedAddress = $0.address
        }
    }

    public var body: some View {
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
        .haThemedText()
        .haDialogSurface()
        .haThemedNavigationTitle()
        .navigationTitle(context.strings.moreInfoSettings)
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(
            isPresented: Binding(get: { pushedAddress != nil }, set: { if !$0 { pushedAddress = nil } })
        ) {
            DashboardMoreInfoHostScreen(address: pushedAddress ?? "")
        }
        .task(id: entityId) {
            let start = ContinuousClock.now
            let entry = await context.loadEntitySettings(entityId)
            await DashboardPushTransition.settle(since: start)
            let unit = context.states.entity(entityId)?.attributes.dictionary["unit_of_measurement"] as? String
            // Read again when the screen comes back from a page it pushed (the labels may have
            // changed there): what was typed and not saved yet stays.
            let hasUnsavedChanges = draft != nil && draft != original
            original = entry.map { EntitySettingsDraft(entry: $0, unitOfMeasurement: unit) }
            if !hasUnsavedChanges {
                draft = original
            }
            hasOwnArea = original?.areaId != nil
            isLoading = false
        }
        .task(id: draft?.effectiveDeviceClass) {
            // The units depend on what the entity measures, which the type select can change.
            guard let draft, let domain = Domain(entityId: entityId), domain == .sensor || domain == .number,
                  let deviceClass = draft.effectiveDeviceClass else {
                convertibleUnits = []
                return
            }
            let units = await context.loadConvertibleUnits(domain, deviceClass)
            if !Task.isCancelled {
                convertibleUnits = units
            }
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
        let rows = Group {
            Section {
                if entity == nil {
                    HAAlertView(context.strings.settingsEntityUnavailable, alertType: .warning)
                }
                if let deviceName = device?.displayName {
                    // An entity that stands for its device's main function has no name of its own.
                    HAListItemSwitch(
                        headline: context.strings.settingsMainEntity(deviceName),
                        supportingText: context.strings.settingsMainEntityDescription,
                        isOn: Binding(
                            get: { binding.wrappedValue.isMainEntity },
                            set: { binding.wrappedValue.setMainEntity($0) }
                        )
                    )
                }
                if device == nil || !binding.wrappedValue.isMainEntity {
                    HAInput(label: context.strings.settingsName, text: binding.name) {
                        if binding.wrappedValue.canRestoreName {
                            fieldButton(.restoreIcon, label: context.strings.settingsRestoreName) {
                                binding.wrappedValue.restoreName()
                            }
                        }
                    }
                }
                // The frontend's `ha-icon-picker`: the entity's own icon stands in the field while
                // none is chosen, and tapping it opens every icon of the font to search.
                HAIconPicker(
                    label: context.strings.settingsIcon,
                    value: binding.wrappedValue.icon.isEmpty ? nil : binding.wrappedValue.icon,
                    fallbackIcon: context.presenter.icon(entityId: entityId, entity: entity, override: nil),
                    onChange: { binding.wrappedValue.icon = $0 ?? "" }
                )
                kindFields(binding, entity: entity)
                HAInput(
                    label: context.strings.settingsEntityId,
                    text: binding.objectId,
                    prefix: binding.wrappedValue.domainPrefix,
                    isRequired: true,
                    keepsCase: true
                ) {
                    fieldButton(.restoreIcon, label: context.strings.settingsRestoreEntityId) {
                        Task {
                            // The id the entity would have if nobody had changed it.
                            if let automatic = await context.loadAutomaticEntityId(entityId) {
                                binding.wrappedValue.entityId = automatic
                            }
                        }
                    }
                    fieldButton(
                        hasCopiedEntityId ? .checkIcon : .contentCopyIcon,
                        label: context.strings.settingsCopyEntityId
                    ) {
                        UIPasteboard.general.string = binding.wrappedValue.entityId
                        hasCopiedEntityId = true
                    }
                }
                if device == nil {
                    // An entity with no device has its area right under its id.
                    areaSelect(binding)
                }
            }
            if !style.isPlatform {
                Color.clear
                    .frame(height: DesignSystem.Spaces.one)
            }
            Section {
                // The labels and the voice assistants have pages of their own among the settings'.
                HAFormFieldBox {
                    HAAddChipButton(context.strings.settingsAddLabel) {
                        pageLink.open(RegistriesRoute.entityLabels(entityId: entityId).address)
                    }
                }
                HAListItemNavigation(
                    headline: context.strings.settingsVoiceAssistants,
                    supportingText: context.strings.settingsVoiceAssistantsDescription
                ) {
                    pageLink.open(RegistriesRoute.entityVoice(entityId: entityId).address)
                }
            }
            Section {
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
                    let mustUseDeviceArea = binding.wrappedValue.mustUseDeviceArea
                    HAListItemSwitch(
                        headline: deviceArea.map { "\(context.strings.settingsUseDeviceArea) (\($0))" }
                            ?? context.strings.settingsUseDeviceArea,
                        // A main entity is where its device is, with no say in it.
                        supportingText: binding.wrappedValue.hasOwnName
                            ? context.strings.settingsUseDeviceAreaDescription
                            : context.strings.settingsUseDeviceAreaRequired,
                        isOn: Binding(
                            get: { mustUseDeviceArea || !hasOwnArea },
                            set: { usesDeviceArea in
                                hasOwnArea = !usesDeviceArea
                                if usesDeviceArea {
                                    binding.wrappedValue.areaId = nil
                                }
                            }
                        )
                    )
                    .disabled(mustUseDeviceArea)
                }
                if device != nil, hasOwnArea, !binding.wrappedValue.mustUseDeviceArea {
                    areaSelect(binding)
                }
            }
        }
        return Group {
            if style.isPlatform {
                HAFormPage { rows }
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) { rows }
                        // `.container` in the frontend: `--ha-space-2` over, `--ha-space-6` beside, `--ha-space-5`
                        // under.
                        .padding(.top, DesignSystem.Spaces.one)
                        .padding(.horizontal, DesignSystem.Spaces.three)
                        .padding(.bottom, DesignSystem.Spaces.two + DesignSystem.Spaces.half)
                }
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .disabled(isSaving)
        .modifier(DashboardBottomBar {
            HAMoreInfoSettingsButtons(
                deleteTitle: context.strings.settingsDelete,
                updateTitle: context.strings.settingsUpdate,
                deleteConfirmation: context.strings.settingsDeleteConfirmation(
                    context.presenter.name(entityId: entityId, entity: entity)
                ),
                cancelTitle: context.strings.cancel,
                // The frontend only lets go of an entity its integration no longer provides.
                canDelete: entity?.attributes.dictionary["restored"] as? Bool == true,
                canUpdate: !changes.isEmpty,
                isSaving: isSaving,
                onDelete: delete,
                onUpdate: { save(changes) }
            )
        })
    }

    private func areaSelect(_ binding: Binding<EntitySettingsDraft>) -> some View {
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

    /// What the kind of entity adds: what it is shown as, its unit, its precision.
    @ViewBuilder
    private func kindFields(_ binding: Binding<EntitySettingsDraft>, entity: HAEntity?) -> some View {
        let draft = binding.wrappedValue
        let presenter = context.presenter
        if draft.showsType, let domain = Domain(entityId: entityId) {
            let options = EntityTypeOptions.options(for: domain, originalDeviceClass: draft.originalDeviceClass)
            let named: ([String]) -> [HASelectOption<String>] = { classes in
                classes.map { HASelectOption(id: $0, title: presenter.deviceClassName($0, domain: domain)) }
                    .sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
            }
            let defaultType = draft.originalDeviceClass.map { presenter.deviceClassName($0, domain: domain) }
                ?? presenter.domainName(domain)
            HASelect(
                label: context.strings.settingsType,
                options: [HASelectOption(
                    id: Self.defaultOption,
                    title: context.strings.settingsTypeDefault(defaultType)
                )]
                    + named(options.related) + named(options.others),
                selection: Binding(
                    get: { draft.deviceClass ?? Self.defaultOption },
                    set: { binding.wrappedValue.deviceClass = $0 == Self.defaultOption ? nil : $0 }
                )
            )
        }
        if draft.showsUnit(convertibleUnits: convertibleUnits) {
            HASelect(
                label: context.strings.settingsUnitOfMeasurement,
                options: convertibleUnits.map { HASelectOption(id: $0, title: $0) },
                selection: Binding(
                    get: { draft.unitOfMeasurement ?? "" },
                    set: { binding.wrappedValue.unitOfMeasurement = $0 }
                )
            )
        }
        if draft.showsPrecision(attributes: entity?.attributes.dictionary ?? [:]) {
            // Each choice is shown on the entity's own reading: "15.6", "15.64".
            let reading = entity.flatMap { Double($0.state) } ?? 0
            let defaultText = draft.suggestedPrecision.map { presenter.number(reading, decimals: $0) }
                ?? presenter.number(reading)
            HASelect(
                label: context.strings.settingsPrecision,
                options: [HASelectOption(
                    id: Self.defaultOption,
                    title: context.strings.settingsPrecisionDefault(defaultText)
                )] + EntitySettingsDraft.precisions.map {
                    HASelectOption(id: String($0), title: presenter.number(reading, decimals: $0))
                },
                selection: Binding(
                    get: { draft.precision.map(String.init) ?? Self.defaultOption },
                    set: { binding.wrappedValue.precision = Int($0) }
                )
            )
        }
    }

    /// The choice that leaves a setting to the entity's integration.
    private static let defaultOption = "default"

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
