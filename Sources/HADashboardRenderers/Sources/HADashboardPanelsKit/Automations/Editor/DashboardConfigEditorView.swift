import HADashboardUIKit
import HAKit
import SwiftUI

/// The editor of an automation or a script (`ha-automation-editor`, `ha-script-editor`), under
/// the system's bar: what is wrong at the top, then its lists of triggers, conditions and actions
/// (a script's sequence and fields), or the blueprint it is made from with its inputs, or the
/// whole as YAML. A block is edited in the inspector, beside the lists where there is room. The
/// bar saves; its menu has what the frontend's has. The host says whether it is drawn as a system
/// form or as the frontend's cards (`DashboardAutomationEditorStyle`).
struct DashboardConfigEditorView<Host: DashboardAutomationsHost>: View {
    @Environment(\.dashboardAutomationsStrings) private var strings
    @Environment(\.dashboardAutomationEditorStyle) private var style
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var host: Host
    @StateObject private var model: DashboardAutomationEditorModel
    private let add: AutomationsAddElement?
    /// Whether it is pushed on a stack rather than the root of a sheet.
    private let isPushed: Bool
    @State private var showsYAML = false
    /// The block edited in the inspector.
    @State private var focus: DashboardAutomationFocus
    /// Why the name is being asked, while it is.
    @State private var naming: DashboardAutomationNaming?
    @State private var changesMode = false
    @State private var confirmsDelete = false
    /// Where the user is going while they are asked what to do with the changes.
    @State private var asking: DashboardAutomationExit?
    /// Where the user goes once the changes are saved or let go of, when that is why they are.
    @State private var exit: DashboardAutomationExit?
    /// The page the frontend's own editor was opened on, while it is shown instead of this one.
    @State private var webAddress: String?
    /// The automation the frontend's editor is on, which this one opens on again.
    @State private var webSource: DashboardEditorSource?
    @State private var confirmsMigrate = false
    /// The same question, asked from the alert that says it is read-only.
    @State private var confirmsMigrateFromAlert = false
    @State private var showsTraces = false
    /// What a copy of this one starts with, once asked for.
    @State private var copy: HADashboardValue?
    @State private var showsCopy = false

    init(
        host: Host,
        kind: ConfigAutomationKind,
        source: DashboardEditorSource,
        isPushed: Bool = true,
        focus: DashboardAutomationFocus = DashboardAutomationFocus()
    ) {
        self.host = host
        self.isPushed = isPushed
        _focus = State(initialValue: focus)
        _model = StateObject(wrappedValue: DashboardAutomationEditorModel(kind: kind, source: source) { request in
            await host.automations(request)
        })
        if case let .new(_, add) = source {
            self.add = add
        } else {
            self.add = nil
        }
    }

    private var kind: ConfigAutomationKind {
        model.kind
    }

    private var isScript: Bool {
        kind == .script
    }

    private var entity: HAEntity? {
        model.entityId(in: context).flatMap(context.states.entity)
    }

    private var title: String {
        model.config.alias ?? (isScript ? strings.editor.newScript : strings.editor.newAutomation)
    }

    var body: some View {
        let editor = strings.editor
        // Read here so the page is drawn again once a copy is asked for, and the copy's page
        // starts from it, not from what this was when the page was last drawn.
        let copy = copy
        Group {
            if let webAddress {
                host.webAutomationEditor(address: webAddress, onMove: webEditorMoved) {
                    useNativeEditor()
                }
            } else {
                native
            }
        }
        .modifier(DashboardAutomationInspectorModifier(focus: $focus) { block in
            blockEditor(block)
        })
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        // Without its button there is no swipe back either, which would drop the changes unasked.
        .navigationBarBackButtonHidden(model.isDirty || webAddress != nil)
        .interactiveDismissDisabled(model.isDirty || webAddress != nil)
        .toolbar(webAddress == nil ? .automatic : .hidden, for: .navigationBar, .tabBar)
        .toolbar {
            if model.isDirty {
                ToolbarItem(placement: .cancellationAction) {
                    askingAboutChanges(before: .leave) {
                        Button(editor.cancel) {
                            asking = .leave
                        }
                    }
                }
            } else if !isPushed {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton()
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(editor.save) {
                    save()
                }
                .disabled(!model.isDirty || model.isSaving || model.phase != .loaded)
            }
            ToolbarItem(placement: .topBarTrailing) {
                askingAboutChanges(before: .webEditor) {
                    askingToMigrate($confirmsMigrate) {
                        Menu {
                            menu
                        } label: {
                            Image(systemSymbol: .ellipsisCircle)
                        }
                        .disabled(model.phase != .loaded)
                        .confirmationDialog(
                            isScript ? editor.deleteScriptTitle : editor.deleteAutomationTitle,
                            isPresented: $confirmsDelete,
                            titleVisibility: .visible
                        ) {
                            Button(editor.delete, role: .destructive) {
                                Task {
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
            }
        }
        .sheet(item: $naming) { naming in
            DashboardAutomationRenameSheet(
                config: model.config,
                defaultName: isScript ? editor.newScript : editor.newAutomation,
                confirmTitle: naming == .saving ? editor.save : editor.rename
            ) { alias, description, icon in
                model.config.alias = alias
                model.config.description = description
                if isScript {
                    model.config.icon = icon
                }
                if naming == .saving {
                    saveNow()
                }
            }
            .modifier(host.surroundings())
            .environment(\.dashboardAutomationEditorStyle, style)
        }
        .sheet(isPresented: $changesMode) {
            DashboardAutomationModeSheet(config: model.config) { mode, max in
                model.config.mode = mode
                model.config.max = max
            }
            .environmentObject(context)
            .modifier(host.surroundings())
            .environment(\.dashboardAutomationEditorStyle, style)
        }
        .navigationDestination(isPresented: $showsTraces) {
            if let id = model.id {
                DashboardTracePage(host: host, domain: isScript ? .script : .automation, itemId: id)
                    .modifier(host.surroundings())
            }
        }
        .navigationDestination(isPresented: $showsCopy) {
            DashboardConfigEditorView(host: host, kind: kind, source: .new(initial: copy, add: nil))
                .modifier(host.surroundings())
                .environment(\.dashboardAutomationEditorStyle, style)
        }
        .task {
            model.isScriptIdTaken = { context.states.entity("script.\($0)") != nil }
            model.entityIdOfStored = { id in
                DashboardTraceChildLink.entityId(
                    domain: kind == .script ? .script : .automation,
                    itemId: id,
                    context: context
                )
            }
            await model.load()
            await DashboardAutomationWordsLoader.load(from: host, config: model.config.value)
        }
    }

    // MARK: Content

    @ViewBuilder
    private var native: some View {
        switch model.phase {
        case .loading:
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case let .failed(message):
            HAEmptyStateView(
                icon: .alertCircleOutlineIcon,
                heading: isScript ? strings.editor.scriptNotEditable : strings.editor.automationNotEditable,
                description: message
            ) {}
        case .loaded:
            switch style {
            case .platform: platformContent
            case .homeAssistant: frontendContent
            }
        }
    }

    private var platformContent: some View {
        Form {
            alerts
            if let description = model.config.description {
                Section {
                    Text(description)
                        .foregroundStyle(.secondary)
                }
            }
            if showsYAML {
                Section {
                    DashboardAutomationYAMLField(label: title, value: yaml, isDisabled: model.isReadOnly)
                }
            } else if model.config.blueprint != nil {
                Section(strings.editor.blueprintHeader) {
                    blueprint
                }
            } else {
                lists
            }
        }
        .dashboardAutomationForm()
    }

    private var frontendContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                alerts
                if let description = model.config.description {
                    Text(description)
                        .haFont(.subheadline)
                        .haTextStyle(.secondary)
                }
                if showsYAML {
                    DashboardAutomationYAMLField(label: title, value: yaml, isDisabled: model.isReadOnly)
                } else if model.config.blueprint != nil {
                    HASectionTitle(strings.editor.blueprintHeader)
                    blueprint
                } else {
                    lists
                }
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollDismissesKeyboard(.interactively)
        .haFormGround()
    }

    /// The configuration as "Edit in YAML" shows it: without its id, which is put back on what is
    /// written.
    private var yaml: Binding<HADashboardValue> {
        Binding(
            get: {
                var fields = model.config.fields
                fields["id"] = nil
                return .object(fields)
            },
            set: { newValue in
                var edited = AutomationEditorConfig(kind: kind, value: newValue)
                edited.fields["id"] = model.config.fields["id"]
                edited.migratedDeprecated = model.config.migratedDeprecated
                model.config = edited
            }
        )
    }

    @ViewBuilder
    private var lists: some View {
        ForEach(model.config.lists, id: \.key) { list in
            DashboardAutomationElementList(
                host: host,
                title: header(list.kind),
                help: isScript ? nil : help(list.kind),
                kind: list.kind,
                elements: elements(list.key),
                isReadOnly: model.isReadOnly,
                target: add?.kind == list.kind ? add : nil,
                inspector: DashboardAutomationInspectorModifier<EmptyView>.isAvailable ? ($focus, list.key) : nil
            )
        }
        if isScript {
            DashboardScriptFieldsSection(
                fields: Binding(get: { model.config.scriptFields }, set: { model.config.scriptFields = $0 }),
                isReadOnly: model.isReadOnly
            )
        }
    }

    private func elements(_ list: String) -> Binding<[HADashboardValue]> {
        Binding(
            get: { model.config[list: list] },
            set: { model.config[list: list] = $0 }
        )
    }

    /// The editor of the block in focus, as the inspector's first screen.
    @ViewBuilder
    private func blockEditor(_ block: DashboardAutomationFocus.Block) -> some View {
        if let kind = model.config.lists.first(where: { $0.key == block.list })?.kind {
            DashboardAutomationElementEditor(
                host: host,
                kind: kind,
                value: DashboardAutomationBindings.block(elements(block.list), at: block.index, kind: kind),
                isReadOnly: model.isReadOnly,
                onDelete: {
                    model.config[list: block.list].remove(at: block.index)
                    focus.removed(at: block.index, from: block.list)
                },
                onClose: { focus.close() }
            )
            .modifier(host.surroundings())
            .environment(\.dashboardAutomationEditorStyle, style)
        }
    }

    private func header(_ kind: AutomationElementKind) -> String {
        switch kind {
        case .trigger: strings.editor.triggersHeader
        case .condition: "\(strings.editor.conditionsHeader) (\(strings.editor.optional))"
        case .action, .unknown: isScript ? strings.editor.sequenceHeader : strings.editor.actionsHeader
        }
    }

    /// What each of an automation's lists is for; the frontend names whoever is reading.
    private func help(_ kind: AutomationElementKind) -> String? {
        switch kind {
        case .trigger: strings.editor.triggersDescription
        case .condition: strings.editor.conditionsDescription(host.context.hass.user?.name ?? "Alice")
        case .action: strings.editor.actionsDescription
        case .unknown: nil
        }
    }

    /// What an automation or script made from a blueprint edits (`blueprint-generic-editor`): the
    /// blueprint, and its inputs.
    @ViewBuilder
    private var blueprint: some View {
        let editor = strings.editor
        if model.blueprints.isEmpty {
            HAInputHelperText(editor.noBlueprints)
        } else {
            HASelect(
                label: editor.blueprintToUse,
                options: model.blueprints.map { HASelectOption(id: $0.path, title: $0.name) },
                selection: Binding(
                    get: { model.config.blueprint?.path ?? "" },
                    set: { model.config.blueprint = AutomationBlueprintUse(path: $0) }
                )
            )
            .disabled(model.isReadOnly)
        }
        if let blueprint = model.blueprint {
            if blueprint.entries.isEmpty, blueprint.error == nil {
                HAInputHelperText(editor.noInputs)
            }
            DashboardBlueprintInputsForm(
                blueprint: blueprint,
                input: Binding(
                    get: { model.config.blueprint?.input ?? [:] },
                    set: { model.config.blueprint?.input = $0 }
                ),
                isDisabled: model.isReadOnly
            )
        }
    }

    @ViewBuilder
    private var alerts: some View {
        let editor = strings.editor
        if let error = model.error {
            HAAlertView(editor.saveFailed(error.isEmpty ? editor.failed : error), alertType: .error)
        }
        ForEach(model.problems, id: \.self) { problem in
            HAAlertView(problem, alertType: .error)
        }
        if model.config.migratedDeprecated {
            HAAlertView(title: editor.deprecatedTitle, alertType: .warning) {
                Text(editor.deprecatedDescription)
            } action: {
                EmptyView()
            }
        }
        if entity?.state == "unavailable" {
            HAAlertView(isScript ? editor.scriptUnavailable : editor.automationUnavailable, alertType: .error)
        }
        if model.blueprintConfig != nil {
            HAAlertView(alertType: .info) {
                Text(isScript ? editor.scriptConfirmTakeControl : editor.automationConfirmTakeControl)
            } action: {
                HStack {
                    Button(editor.yes) {
                        model.confirmTakeControl()
                    }
                    Button(editor.no) {
                        model.cancelTakeControl()
                    }
                }
                // In a form's row, any other style has both pressed at once.
                .buttonStyle(.borderless)
            }
        } else if model.isReadOnly {
            HAAlertView(alertType: .warning) {
                Text(isScript ? editor.scriptReadOnly : editor.automationReadOnly)
            } action: {
                askingToMigrate($confirmsMigrateFromAlert) {
                    Button(editor.migrate) {
                        confirmsMigrateFromAlert = true
                    }
                }
            }
        }
        if !isScript, let entity, entity.state == "off" {
            HAAlertView(alertType: .info) {
                Text(editor.automationDisabled)
            } action: {
                Button(editor.enable) {
                    setEnabled(true)
                }
            }
        }
    }

    // MARK: Menu

    @ViewBuilder
    private var menu: some View {
        let editor = strings.editor
        let entity = entity
        Button {
            if let entity {
                context.perform(.moreInfo(entityId: entity.entityId))
            }
        } label: {
            Label(editor.showInfo, systemSymbol: .infoCircle)
        }
        .disabled(entity == nil)
        Button {
            run()
        } label: {
            Label(isScript ? editor.runScript : editor.runActions, systemSymbol: .play)
        }
        .disabled(entity == nil)
        Button {
            focus.close()
            showsTraces = true
        } label: {
            Label(editor.showTrace, systemSymbol: .pointTopleftDownCurvedtoPointBottomrightUp)
        }
        .disabled(model.id == nil)
        Button {
            naming = .renaming
        } label: {
            Label(editor.rename, systemSymbol: .pencil)
        }
        .disabled(model.isReadOnly || showsYAML)
        if model.config.blueprint == nil {
            Button {
                changesMode = true
            } label: {
                Label(editor.changeMode, systemSymbol: .arrowTriangleBranch)
            }
            .disabled(model.isReadOnly || showsYAML)
        }
        Button {
            if model.isReadOnly {
                confirmsMigrate = true
            } else {
                openCopy(keepingAlias: false)
            }
        } label: {
            Label(model.isReadOnly ? editor.migrate : editor.duplicate, systemSymbol: .plusSquareOnSquare)
        }
        .disabled(model.blueprintConfig != nil || (!model.isReadOnly && model.id == nil))
        if model.config.blueprint != nil {
            Button {
                focus.close()
                Task { await model.takeControl() }
            } label: {
                Label(editor.takeControl, systemSymbol: .docBadgeGearshape)
            }
            .disabled(model.isReadOnly)
        }
        Button {
            focus.close()
            showsYAML.toggle()
        } label: {
            Label(showsYAML ? editor.editUI : editor.editYAML, systemSymbol: .listBullet)
        }
        if !isScript, host.offersWebAutomationEditor {
            Button {
                if model.isDirty {
                    asking = .webEditor
                } else {
                    go(.webEditor)
                }
            } label: {
                Label(editor.useWebEditor, systemSymbol: .globe)
            }
            .disabled(model.blueprintConfig != nil)
        }
        Divider()
        if !isScript {
            Button {
                setEnabled(entity?.state == "off")
            } label: {
                Label(
                    entity?.state == "off" ? editor.enable : editor.disable,
                    systemSymbol: entity?.state == "off" ? .playCircle : .stopCircle
                )
            }
            .disabled(entity == nil)
        }
        Button(role: .destructive) {
            confirmsDelete = true
        } label: {
            Label(editor.delete, systemSymbol: .trash)
        }
        .disabled(model.id == nil || model.isReadOnly)
    }

    // MARK: Questions, each on the button that asks it

    /// What asks to leave the changes behind, with the question what to do with them.
    private func askingAboutChanges(
        before exit: DashboardAutomationExit,
        @ViewBuilder trigger: () -> some View
    ) -> some View {
        let editor = strings.editor
        return trigger()
            .confirmationDialog(
                editor.unsavedTitle,
                isPresented: Binding(get: { asking == exit }, set: { isAsking in
                    if !isAsking, asking == exit {
                        asking = nil
                    }
                }),
                titleVisibility: .visible
            ) {
                Button(editor.save) {
                    save(then: exit)
                }
                Button(editor.discard, role: .destructive) {
                    go(exit)
                }
                Button(editor.cancel, role: .cancel) {}
            } message: {
                Text(isScript ? editor.unsavedScriptText : editor.unsavedAutomationText)
            }
    }

    /// What asks to migrate one that is read-only, with the question whether to.
    private func askingToMigrate(
        _ isAsking: Binding<Bool>,
        @ViewBuilder trigger: () -> some View
    ) -> some View {
        let editor = strings.editor
        return trigger()
            .confirmationDialog(
                isScript ? editor.migrateScriptTitle : editor.migrateAutomationTitle,
                isPresented: isAsking,
                titleVisibility: .visible
            ) {
                Button(editor.migrate) {
                    openCopy(keepingAlias: true)
                }
                Button(editor.cancel, role: .cancel) {}
            } message: {
                Text(isScript ? editor.migrateScriptText : editor.migrateAutomationText)
            }
    }

    // MARK: Actions

    /// Saves, asking a new one's name first when it has none (`_promptAutomationAlias`).
    /// - Parameter exit: where the user goes once it is saved, when they were on their way.
    private func save(then exit: DashboardAutomationExit? = nil) {
        self.exit = exit
        if model.id == nil, model.config.alias == nil {
            naming = .saving
        } else {
            saveNow()
        }
    }

    private func saveNow() {
        Task {
            if await model.save() {
                go(exit)
            }
        }
    }

    private func go(_ exit: DashboardAutomationExit?) {
        switch exit {
        case .leave:
            dismiss()
        case .webEditor:
            focus.close()
            let address = model.webAddress
            webSource = AutomationsRoute(address: address).flatMap(DashboardEditorSource.init(automation:))
            webAddress = address
        case nil:
            break
        }
    }

    // MARK: The frontend's editor

    private func webEditorMoved(to path: String) {
        // What it still says while it is taken down is no place to go.
        guard webAddress != nil else {
            return
        }
        switch AutomationWebEditorLocation(path: path) {
        case let .automation(route):
            webSource = DashboardEditorSource(automation: route)
        case .list:
            dismiss()
        case let .elsewhere(path):
            useNativeEditor()
            context.perform(.navigate(path: path))
        case .starting:
            break
        }
    }

    /// Goes back to the native editor, on the automation the frontend's was on, as the server has
    /// it now.
    private func useNativeEditor() {
        guard webAddress != nil else {
            return
        }
        webAddress = nil
        showsYAML = false
        let source = webSource ?? model.source
        Task {
            await model.reload(source)
            await DashboardAutomationWordsLoader.load(from: host, config: model.config.value)
        }
    }

    private func run() {
        guard let entityId = entity?.entityId else {
            return
        }
        Task {
            await model
                .perform(isScript ? .runScript(entityId: entityId, variables: nil) : .runAutomation(entityId: entityId))
        }
    }

    private func setEnabled(_ isEnabled: Bool) {
        guard let entityId = entity?.entityId else {
            return
        }
        Task {
            await model.perform(.setAutomationEnabled(entityId: entityId, isEnabled: isEnabled))
        }
    }

    private func openCopy(keepingAlias: Bool) {
        focus.close()
        copy = model.config.duplicate(keepingAlias: keepingAlias)
        showsCopy = true
    }
}

#Preview {
    NavigationStack {
        DashboardConfigEditorView(
            host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
            kind: .automation,
            source: .stored(id: "1700000000001")
        )
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}

#Preview("Platform") {
    NavigationStack {
        DashboardConfigEditorView(
            host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
            kind: .automation,
            source: .stored(id: "1700000000001")
        )
    }
    .environment(\.dashboardAutomationEditorStyle, .platform)
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
