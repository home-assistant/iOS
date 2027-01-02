import HADashboardUIKit
import HAKit
import SwiftUI

/// The scene editor of Home Assistant's settings (`ha-scene-editor`): `/config/scene/edit/<id>`
/// and `/config/scene/edit/new`. The scene's name and icon, then its devices and the entities
/// added on their own, each with the state the scene puts it in. In Review Mode they can be
/// removed; Live Edit applies the scene to the home, where devices and entities are added and
/// changed from their own details, and saving keeps what they are then. It is drawn as the
/// automation editor is (`DashboardAutomationEditorStyle`).
public struct DashboardSceneEditorPage<Host: DashboardAutomationsHost>: View {
    @Environment(\.dashboardAutomationsStrings) private var strings
    @Environment(\.dashboardAutomationEditorStyle) private var style
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var host: Host
    @StateObject private var model: DashboardSceneEditorModel
    private let isPushed: Bool
    @State private var confirmsDelete = false
    @State private var confirmsLeave = false
    @State private var confirmsLive = false
    @State private var copy: HADashboardValue?
    @State private var showsCopy = false

    /// - Parameters:
    ///   - initialConfig: what a new scene starts with, when it is a copy of another.
    ///   - isPushed: whether it is pushed on a stack. At the root of a sheet it is not, and is given
    ///     a close button.
    public init(host: Host, sceneId: String?, initialConfig: HADashboardValue? = nil, isPushed: Bool = true) {
        self.host = host
        self.isPushed = isPushed
        _model = StateObject(wrappedValue: DashboardSceneEditorModel(
            sceneId: sceneId,
            initialConfig: initialConfig
        ) { request in
            await host.automations(request)
        })
    }

    /// The scene's entity, once the server made one for it.
    private var sceneEntityId: String? {
        guard let id = model.id else {
            return nil
        }
        return context.states.snapshot.all.first { entity in
            entity.entityId.hasPrefix("scene.") && entity.attributes["id"] as? String == id
        }?.entityId
    }

    private var title: String {
        model.config.name.isEmpty ? strings.scenes.newScene : model.config.name
    }

    public var body: some View {
        let words = strings.scenes
        let editor = strings.editor
        // Read here so the page is drawn again once a copy is asked for, and the copy's page
        // starts from it, not from what this was when the page was last drawn.
        let copy = copy
        Group {
            switch model.phase {
            case .loading:
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            case let .failed(message):
                HAEmptyStateView(icon: .alertCircleOutlineIcon, heading: words.notEditable, description: message) {}
            case .loaded:
                switch style {
                case .platform: platformContent
                case .homeAssistant: frontendContent
                }
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(model.isDirty)
        .interactiveDismissDisabled(model.isDirty)
        .toolbar {
            if model.isDirty {
                ToolbarItem(placement: .cancellationAction) {
                    Button(editor.cancel) {
                        confirmsLeave = true
                    }
                    .confirmationDialog(words.unsavedTitle, isPresented: $confirmsLeave, titleVisibility: .visible) {
                        Button(editor.leave, role: .destructive) {
                            Task {
                                // The home is put back as it was before the scene was tried on it.
                                // When that fails it is said, and asking again leaves as it is.
                                if model.mode == .live, await !model.exitLive() {
                                    return
                                }
                                dismiss()
                            }
                        }
                        Button(editor.stay, role: .cancel) {}
                    } message: {
                        Text(words.unsavedText)
                    }
                }
            } else if !isPushed {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton()
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(editor.save) {
                    Task { await model.save() }
                }
                .disabled(!model.isDirty || model.isSaving || model.config.name.isEmpty || model.phase != .loaded)
            }
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    menu
                } label: {
                    Image(systemSymbol: .ellipsisCircle)
                }
                .disabled(model.phase != .loaded)
                .confirmationDialog(words.deleteTitle, isPresented: $confirmsDelete, titleVisibility: .visible) {
                    Button(editor.delete, role: .destructive) {
                        Task {
                            // The home first: with the scene gone there is no editor to put it back from.
                            if !model.storedStates.isEmpty, await !model.exitLive() {
                                return
                            }
                            if await model.delete() {
                                dismiss()
                            }
                        }
                    }
                    Button(editor.cancel, role: .cancel) {}
                } message: {
                    Text(editor.deleteText(title))
                }
            }
        }
        .navigationDestination(isPresented: $showsCopy) {
            DashboardSceneEditorPage(host: host, sceneId: nil, initialConfig: copy)
                .modifier(host.surroundings())
                .environment(\.dashboardAutomationEditorStyle, style)
        }
        .task {
            model.currentState = { entityId in
                context.states.entity(entityId).map { entity in
                    SceneConfig.snapshot(
                        state: entity.state,
                        attributes: HADashboardValue(any: entity.attributes.dictionary).objectValue ?? [:]
                    )
                }
            }
            await model.load()
        }
    }

    // MARK: Content

    @ViewBuilder
    private func alerts(isLive: Bool) -> some View {
        let words = strings.scenes
        let editor = strings.editor
        if let error = model.error {
            HAAlertView(error.isEmpty ? strings.editor.failed : error, alertType: .error)
        }
        HAAlertView(title: isLive ? words.liveEdit : words.reviewMode, alertType: .info) {
            Text(isLive ? words.liveEditDetail : words.reviewModeDetail)
        } action: {
            Button(isLive ? words.switchToReview : words.liveEdit) {
                toggleLive()
            }
            .disabled(model.isSwitching)
            .confirmationDialog(words.liveEdit, isPresented: $confirmsLive, titleVisibility: .visible) {
                Button(words.saveBeforeLive) {
                    Task {
                        if await model.save() {
                            await model.enterLive(sceneEntityId: sceneEntityId)
                        }
                    }
                }
                Button(editor.cancel, role: .cancel) {}
            } message: {
                Text(words.enterLiveUnsaved)
            }
        }
    }

    @ViewBuilder
    private var fields: some View {
        let words = strings.scenes
        HAInput(
            label: words.name,
            text: Binding(get: { model.config.name }, set: { model.config.name = $0 }),
            isRequired: true,
            keepsCase: true
        )
        HAIconPicker(label: words.icon, value: model.config.icon, onChange: { model.config.icon = $0 })
    }

    private var platformContent: some View {
        let words = strings.scenes
        let isLive = model.mode == .live
        let grouped = grouped
        return Form {
            alerts(isLive: isLive)
            Section { fields }
            ForEach(grouped.devices, id: \.id) { device in
                Section(device.name) {
                    ForEach(device.entities, id: \.self) { entityId in
                        platformEntityRow(entityId, isLive: isLive)
                    }
                    Button(words.removeDevice, role: .destructive) {
                        model.remove(entityIds: device.entities)
                    }
                }
            }
            if isLive || grouped.devices.isEmpty {
                Section {
                    if isLive {
                        deviceAdder
                    }
                } header: {
                    Text(words.devicesHeader)
                } footer: {
                    Text(isLive ? words.devicesIntroduction : words.devicesIntroductionReview)
                }
            }
            Section {
                ForEach(grouped.single, id: \.self) { entityId in
                    platformEntityRow(entityId, isLive: isLive)
                }
                .onDelete { offsets in
                    model.remove(entityIds: offsets.map { grouped.single[$0] })
                }
                if isLive {
                    entityAdder
                }
            } header: {
                Text(words.entitiesHeader)
            } footer: {
                if isLive || grouped.single.isEmpty {
                    Text(isLive ? words.entitiesIntroduction : words.entitiesIntroductionReview)
                }
            }
        }
        .dashboardAutomationForm()
    }

    private var frontendContent: some View {
        let isLive = model.mode == .live
        return ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                alerts(isLive: isLive)
                fields
                devices(isLive: isLive)
                entities(isLive: isLive)
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollDismissesKeyboard(.interactively)
        .haFormGround()
    }

    /// The scene's entities that came with a device, by device, and those added on their own.
    private var grouped: (devices: [(id: String, name: String, entities: [String])], single: [String]) {
        let entityOnly = model.config.entityOnly
        var byDevice: [String: [String]] = [:]
        var single: [String] = []
        for entityId in model.config.entities.keys.sorted() {
            if !entityOnly.contains(entityId), let deviceId = context.hass.entities[entityId]?.deviceId {
                byDevice[deviceId, default: []].append(entityId)
            } else {
                single.append(entityId)
            }
        }
        let devices = byDevice.map { id, entities in
            (id: id, name: context.hass.devices[id]?.displayName ?? id, entities: entities)
        }
        return (devices.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }, single)
    }

    @ViewBuilder
    private func devices(isLive: Bool) -> some View {
        let words = strings.scenes
        let devices = grouped.devices
        HASectionTitle(words.devicesHeader)
        if isLive || devices.isEmpty {
            HAInputHelperText(isLive ? words.devicesIntroduction : words.devicesIntroductionReview)
        }
        ForEach(devices, id: \.id) { device in
            HAGroupedList(header: device.name) {
                ForEach(device.entities, id: \.self) { entityId in
                    entityRow(entityId, isLive: isLive)
                }
                HAListItemButton(headline: words.removeDevice, icon: .deleteIcon, endIcon: nil) {
                    model.remove(entityIds: device.entities)
                }
            }
        }
        if isLive {
            deviceAdder
        }
    }

    private var deviceAdder: some View {
        DashboardSelectorView(
            selector: HADashboardSelector(["device": .object([:])]) ?? .template,
            value: Binding(get: { nil }, set: { add(deviceId: $0?.stringValue) }),
            label: strings.scenes.addDevice
        )
    }

    @ViewBuilder
    private func entities(isLive: Bool) -> some View {
        let words = strings.scenes
        let single = grouped.single
        HASectionTitle(words.entitiesHeader)
        if isLive || single.isEmpty {
            HAInputHelperText(isLive ? words.entitiesIntroduction : words.entitiesIntroductionReview)
        }
        if !single.isEmpty {
            HAGroupedList {
                ForEach(single, id: \.self) { entityId in
                    entityRow(entityId, isLive: isLive, removes: true)
                }
            }
        }
        if isLive {
            entityAdder
        }
    }

    private var entityAdder: some View {
        DashboardSelectorView(
            selector: HADashboardSelector(["entity": ["filter": [["domain": .array(offeredDomains)]]]]) ?? .template,
            value: Binding(
                get: { nil },
                set: { picked in
                    if let entityId = picked?.stringValue {
                        model.add(entityId: entityId, entityOnly: true)
                    }
                }
            ),
            label: strings.scenes.addEntity
        )
    }

    /// The domains whose entities a scene can hold, among those the home has.
    private var offeredDomains: [HADashboardValue] {
        Set(context.states.snapshot.all.compactMap { $0.entityId.split(separator: ".").first.map(String.init) })
            .subtracting(SceneConfig.ignoredDomains)
            .sorted()
            .map(HADashboardValue.string)
    }

    /// An entity of the scene: its name and the state the scene puts it in (in Live Edit, the one
    /// it is in). A tap opens its details, where Live Edit changes it.
    private func entityRow(_ entityId: String, isLive: Bool, removes: Bool = false) -> some View {
        let entity = context.states.entity(entityId)
        return HAListItemButton {
            context.perform(.moreInfo(entityId: entityId))
        } content: {
            HAListItemText(headline: context.entityName(entityId), supportingText: stateText(entityId, isLive: isLive))
        } start: {
            DashboardConfigIcon(icon: context.presenter.icon(entityId: entityId, entity: entity))
        } end: {
            if removes {
                Button {
                    model.remove(entityIds: [entityId])
                } label: {
                    MaterialDesignIconsImage(icon: .deleteIcon, size: 24)
                }
                .accessibilityLabel(strings.scenes.removeEntity)
            }
        }
    }

    private func platformEntityRow(_ entityId: String, isLive: Bool) -> some View {
        Button {
            context.perform(.moreInfo(entityId: entityId))
        } label: {
            HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                DashboardConfigIcon(
                    icon: context.presenter.icon(entityId: entityId, entity: context.states.entity(entityId))
                )
                .foregroundStyle(Color.accentColor)
                Text(context.entityName(entityId))
                    .foregroundStyle(Color.primary)
                Spacer()
                if let text = stateText(entityId, isLive: isLive) {
                    Text(text)
                        .foregroundStyle(Color.secondary)
                }
            }
            .contentShape(Rectangle())
        }
    }

    /// The state the scene puts an entity in; in Live Edit, the one it is in.
    private func stateText(_ entityId: String, isLive: Bool) -> String? {
        let entity = context.states.entity(entityId)
        let state = isLive ? entity?.state : model.config.state(of: entityId)
        return state.map { state in entity.map { context.presenter.stateName(state, of: $0) } ?? state }
    }

    // MARK: Menu and actions

    @ViewBuilder
    private var menu: some View {
        let words = strings.scenes
        let editor = strings.editor
        let entityId = sceneEntityId
        Button {
            if let entityId {
                Task { await model.perform(.activateScene(entityId: entityId)) }
            }
        } label: {
            Label(words.apply, systemSymbol: .play)
        }
        .disabled(entityId == nil || model.mode == .live)
        Button {
            if let entityId {
                context.perform(.moreInfo(entityId: entityId))
            }
        } label: {
            Label(editor.showInfo, systemSymbol: .infoCircle)
        }
        .disabled(entityId == nil)
        Button {
            copy = model.config.duplicate(suffix: words.duplicateSuffix)
            showsCopy = true
        } label: {
            Label(words.duplicateScene, systemSymbol: .plusSquareOnSquare)
        }
        .disabled(model.id == nil)
        Divider()
        Button(role: .destructive) {
            confirmsDelete = true
        } label: {
            Label(words.deleteScene, systemSymbol: .trash)
        }
        .disabled(model.id == nil)
    }

    /// Into Live Edit, once what was changed is saved (the frontend asks to save first); out of
    /// it, with the home put back.
    private func toggleLive() {
        if model.mode == .live {
            Task { await model.exitLive() }
        } else if model.config != model.saved {
            confirmsLive = true
        } else {
            Task { await model.enterLive(sceneEntityId: sceneEntityId) }
        }
    }

    /// Adds a device: each of its entities a scene can hold.
    private func add(deviceId: String?) {
        guard let deviceId else {
            return
        }
        for (entityId, entry) in context.hass.entities where entry.deviceId == deviceId {
            let domain = entityId.split(separator: ".").first.map(String.init) ?? ""
            if !SceneConfig.ignoredDomains.contains(domain) {
                model.add(entityId: entityId, entityOnly: false)
            }
        }
    }
}

#Preview {
    NavigationStack {
        DashboardSceneEditorPage(
            host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
            sceneId: "1700000000010"
        )
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
