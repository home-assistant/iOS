import HADashboardUIKit
import SwiftUI

/// A list of triggers, conditions or actions as the editors show one (`ha-automation-trigger`,
/// `ha-automation-condition`, `ha-automation-action`): a row for each, saying what it is, that
/// opens its editor (in the inspector where the page has one, over the block's it is in otherwise); a long press
/// offers what the frontend's row menu does (duplicate, move, disable, delete); and a last row that
/// adds one, of a type picked from a menu. A list opened for an entity, a device or an area starts
/// by asking what to add, as the frontend's opens its dialog. In a `Form` it is a section of it,
/// whose rows can also be swiped away and dragged.
struct DashboardAutomationElementList<Host: DashboardAutomationsHost>: View {
    @Environment(\.dashboardAutomationsStrings) private var strings
    @Environment(\.dashboardAutomationEditorStyle) private var editorStyle
    @Environment(\.dashboardAutomationColumn) private var column
    @Environment(\.haComponentStyle) private var style
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject var host: Host
    let title: String?
    /// What the list is for, said under it while it is empty.
    var help: String?
    let kind: AutomationElementKind
    @Binding var elements: [HADashboardValue]
    var isReadOnly = false
    /// The entity, device or area a new element starts with.
    var target: AutomationsAddElement?
    /// The page's inspector, and what this list is called in it. A list inside a block has none: its
    /// rows push, or open over the block in the inspector's column.
    var inspector: (focus: Binding<DashboardAutomationFocus>, list: String)?
    @State private var picksPlatform = false
    @State private var picksAction = false
    /// Whether the list asked by itself already, which it does once.
    @State private var hasAsked = false
    /// Whether an integration's block was just added, which opens once the picker is gone.
    @State private var opensPicked = false

    private var describer: AutomationElementDescriber {
        context.automationDescriber(strings.elements)
    }

    var body: some View {
        if style == .platformRow {
            section
        } else {
            groupedList
        }
    }

    private var section: some View {
        Section {
            ForEach(Array(elements.enumerated()), id: \.offset) { index, value in
                row(index, value)
                    .listRowBackground(isFocused(index) ? Color.accentColor.opacity(0.15) : nil)
            }
            .onDelete(perform: isReadOnly ? nil : remove)
            .onMove(perform: isReadOnly ? nil : move)
            if !isReadOnly {
                // What a list presents belongs to one row: on the section, every row would have it.
                addMenu
                    .onAppear(perform: askWhatToAdd)
            }
        } header: {
            if let title {
                Text(title)
            }
        } footer: {
            if let help, elements.isEmpty {
                Text(help)
            }
        }
    }

    private var groupedList: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            HAGroupedList(header: title) {
                ForEach(Array(elements.enumerated()), id: \.offset) { index, value in
                    row(index, value)
                }
                if !isReadOnly {
                    addMenu
                }
            }
            if let help, elements.isEmpty {
                Text(help)
                    .haFont(.footnote)
                    .haTextStyle(.secondary)
                    .padding(.horizontal, DesignSystem.Spaces.oneAndHalf)
            }
        }
        .onAppear(perform: askWhatToAdd)
    }

    private func askWhatToAdd() {
        guard !hasAsked, !isReadOnly, elements.isEmpty, target?.target != nil else {
            return
        }
        hasAsked = true
        if kind == .action {
            picksAction = true
        } else {
            picksPlatform = true
        }
    }

    private func isFocused(_ index: Int) -> Bool {
        inspector.map { $0.focus.wrappedValue.isFocused(index, in: $0.list) } ?? false
    }

    private func row(_ index: Int, _ value: HADashboardValue) -> some View {
        let element = AutomationElement(kind: kind, value: value)
        let isFocused = isFocused(index)
        return Group {
            if let inspector {
                Button {
                    inspector.focus.wrappedValue.open(index, in: inspector.list)
                } label: {
                    rowLabel(element, isFocused: isFocused)
                }
            } else if let column {
                Button {
                    column.open { nestedEditor(index) }
                } label: {
                    rowLabel(element, isFocused: false)
                }
            } else {
                NavigationLink {
                    nestedEditor(index)
                } label: {
                    rowLabel(element, isFocused: false)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isFocused ? .isSelected : [])
        .contextMenu {
            if !isReadOnly {
                rowMenu(index, element)
            }
        }
    }

    /// The editor of a block of a list that is itself in a block.
    private func nestedEditor(_ index: Int) -> some View {
        DashboardAutomationElementEditor(
            host: host,
            kind: kind,
            value: DashboardAutomationBindings.block($elements, at: index, kind: kind),
            isReadOnly: isReadOnly,
            onDelete: { remove(index) }
        )
        .modifier(host.surroundings())
        .environment(\.dashboardAutomationEditorStyle, editorStyle)
    }

    @ViewBuilder
    private func rowLabel(_ element: AutomationElement, isFocused: Bool) -> some View {
        if style == .platformRow {
            platformRowLabel(element)
        } else {
            frontendRowLabel(element, isFocused: isFocused)
        }
    }

    private func rowText(_ element: AutomationElement) -> some View {
        DashboardAutomationElementText(
            describer.describe(element.value, kind: kind),
            note: element.isEnabled ? nil : strings.editor.disabled
        )
    }

    private func platformRowLabel(_ element: AutomationElement) -> some View {
        HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
            if let icon = context.automationIcon(element) {
                MaterialDesignIconsImage(icon: icon, size: 24)
                    .foregroundStyle(Color.accentColor)
                    .accessibilityHidden(true)
            }
            rowText(element)
                .frame(maxWidth: .infinity, alignment: .leading)
            // A link's row has the system's own.
            if inspector != nil || column != nil {
                Image(systemSymbol: .chevronRight)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Color(uiColor: .tertiaryLabel))
                    .accessibilityHidden(true)
            }
        }
        .opacity(element.isEnabled ? 1 : 0.6)
        .contentShape(Rectangle())
    }

    private func frontendRowLabel(_ element: AutomationElement, isFocused: Bool) -> some View {
        HAListItemBase {
            rowText(element)
        } start: {
            HAListItemIcon(icon: context.automationIcon(element))
        } end: {
            HAListItemIcon(icon: .chevronRightIcon)
        }
        .opacity(element.isEnabled ? 1 : 0.6)
        // A grouped list's rows paint their own background, the list's showing between them.
        .haThemedText()
        .background(isFocused ? Color.haPrimary.opacity(0.15) : .clear)
        .background(Color.haCardBackground)
        .contentShape(Rectangle())
    }

    @ViewBuilder
    private func rowMenu(_ index: Int, _ element: AutomationElement) -> some View {
        Button {
            elements.insert(element.value, at: index + 1)
            follow { $0.inserted(at: index + 1, in: $1) }
        } label: {
            Label(strings.editor.duplicate, systemSymbol: .plusSquareOnSquare)
        }
        if index > 0 {
            Button {
                elements.swapAt(index, index - 1)
                follow { $0.swapped(index, index - 1, in: $1) }
            } label: {
                Label(strings.editor.moveUp, systemSymbol: .arrowUp)
            }
        }
        if index < elements.count - 1 {
            Button {
                elements.swapAt(index, index + 1)
                follow { $0.swapped(index, index + 1, in: $1) }
            } label: {
                Label(strings.editor.moveDown, systemSymbol: .arrowDown)
            }
        }
        Button {
            var changed = element
            changed.isEnabled.toggle()
            elements[index] = changed.value
        } label: {
            Label(
                element.isEnabled ? strings.editor.disable : strings.editor.enable,
                systemSymbol: element.isEnabled ? .stopCircle : .playCircle
            )
        }
        Button(role: .destructive) {
            remove(index)
        } label: {
            Label(strings.editor.delete, systemSymbol: .trash)
        }
    }

    private func remove(_ offsets: IndexSet) {
        for index in offsets.sorted(by: >) {
            remove(index)
        }
    }

    private func move(_ offsets: IndexSet, to destination: Int) {
        elements.move(fromOffsets: offsets, toOffset: destination)
        // A drag moves one; its destination is counted with the row still in its old place.
        if let source = offsets.first {
            follow { $0.moved(from: source, to: destination > source ? destination - 1 : destination, in: $1) }
        }
    }

    private func remove(_ index: Int) {
        if elements.indices.contains(index) {
            elements.remove(at: index)
            follow { $0.removed(at: index, from: $1) }
        }
    }

    /// Tells the page's inspector what changed in the list, by the name it knows the list by.
    private func follow(_ change: (inout DashboardAutomationFocus, String) -> Void) {
        if let inspector {
            change(&inspector.focus.wrappedValue, inspector.list)
        }
    }

    /// Opens the block that was just added, which is the last.
    private func openLast() {
        follow { $0.open(elements.count - 1, in: $1) }
    }

    private var addTitle: String {
        switch kind {
        case .trigger: strings.editor.addTrigger
        case .condition: strings.editor.addCondition
        case .action, .unknown: strings.editor.addAction
        }
    }

    /// The types a new element can be, each with what it starts as.
    private var choices: [(name: String, value: HADashboardValue)] {
        let words = strings.elements
        switch kind {
        case .trigger:
            return AutomationTriggerType.offered.map {
                (words.typeName(kind: kind, type: $0.rawValue), AutomationElement.new(trigger: $0))
            }
        case .condition:
            return AutomationConditionType.offered.map {
                (words.typeName(kind: kind, type: $0.rawValue), AutomationElement.new(condition: $0))
            }
        case .action:
            return AutomationActionType.offered.map {
                (words.typeName(kind: kind, type: $0.stringKey), AutomationElement.new(action: $0))
            }
        case .unknown:
            return []
        }
    }

    private var choiceButtons: some View {
        ForEach(Array(choices.enumerated()), id: \.offset) { _, choice in
            Button(choice.name) {
                elements.append(AutomationElement(kind: kind, value: choice.value).targeting(target).value)
                openLast()
            }
        }
    }

    private var addMenu: some View {
        Menu {
            choiceButtons
            if kind == .trigger || kind == .condition {
                Divider()
                Button(strings.elements.fromIntegrations) {
                    picksPlatform = true
                }
            }
        } label: {
            if style == .platformRow {
                Label(addTitle, systemSymbol: .plus)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
            } else {
                HAListItemBase {
                    HAListItemText(headline: addTitle)
                } start: {
                    HAListItemIcon(icon: .plusIcon)
                } end: {
                    EmptyView()
                }
                .haThemedText()
                .background(Color.haCardBackground)
                .contentShape(Rectangle())
            }
        }
        .confirmationDialog(addTitle, isPresented: $picksAction, titleVisibility: .visible) {
            choiceButtons
        }
        .sheet(isPresented: $picksPlatform, onDismiss: {
            // The inspector may be a sheet too, and only one is shown at a time.
            if opensPicked {
                opensPicked = false
                openLast()
            }
        }) {
            DashboardAutomationPlatformPicker(host: host, kind: kind) { picked in
                var element = AutomationElement(kind: kind, value: picked)
                // An integration's trigger or condition takes the target it was opened for.
                if let target = target?.target {
                    element.set("target", target)
                }
                elements.append(element.value)
                opensPicked = true
                // Its row says it in the server's words, which are read once for its integration.
                Task { await DashboardAutomationWordsLoader.load(from: host, config: element.value) }
            }
            .modifier(host.surroundings())
        }
    }
}

#Preview {
    NavigationStack {
        ScrollView {
            DashboardAutomationElementList(
                host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
                title: "When",
                kind: .trigger,
                elements: .constant(DashboardEditorPreviewFixtures.morningLights["triggers"]?.arrayValue ?? [])
            )
            .padding()
        }
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}

#Preview("Platform") {
    NavigationStack {
        Form {
            DashboardAutomationElementList(
                host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
                title: "When",
                kind: .trigger,
                elements: .constant(DashboardEditorPreviewFixtures.morningLights["triggers"]?.arrayValue ?? [])
            )
        }
        .dashboardAutomationForm()
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
