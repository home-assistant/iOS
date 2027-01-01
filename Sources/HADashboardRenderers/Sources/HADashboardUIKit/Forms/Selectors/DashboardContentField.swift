import HAKit
import SwiftUI

/// What a line about an entity says, piece by piece: the frontend's `ha-entity-content-picker` for
/// `primary` and `secondary`, `ha-entity-name-picker` for a name and
/// `ha-entity-state-content-picker` for what is said of a state. A chip for each piece, which is
/// dragged to another place, picked again with a tap and taken out with its cross.
///
/// A piece the app does not know is shown by its type and kept as it was written.
struct DashboardContentField: View {
    @EnvironmentObject private var context: DashboardContext
    @State private var listID = UUID().uuidString
    @State private var isPicking = false
    @State private var isTyping = false
    @State private var editedIndex: Int?
    @State private var text = ""
    let request: DashboardSelectorRequest
    let notation: DashboardContentNotation
    let kinds: [HADashboardEntityContentKind]
    /// What the line says while nothing is set, which editing it starts from.
    var defaultParts: [HADashboardEntityContentPart] = []
    /// The names offered: `state_content` offers them only where the card asks for them.
    var names: [HADashboardEntityNameType] = HADashboardEntityNameType.allCases.filter { $0 != .unknown }

    private static let picker = "ui.components.entity.entity-content-picker"

    private var words: DashboardFrontendWords { context.strings.form.words }
    private var entity: HAEntity? { request.contextEntityId.flatMap(context.states.entity) }

    private var items: [HADashboardValue] {
        request.value == nil ? defaultParts.compactMap(notation.item) : notation.items(request.value)
    }

    var body: some View {
        let items = items
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            Text(request.markedLabel)
                .haFont(.system(size: 14))
                .haTextStyle(.primary)
            FlowLayout(spacing: DesignSystem.Spaces.one) {
                ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                    chip(item, at: index, of: items)
                }
                HAAddChipButton(words.text("ui.common.add"), icon: .plusIcon) {
                    editedIndex = nil
                    isPicking = true
                }
                .disabled(request.isDisabled)
                if request.value != nil, !defaultParts.isEmpty, !request.isDisabled {
                    HAIconButton(
                        icon: .restoreIcon,
                        label: words.text("\(Self.picker).restore"),
                        action: { request.$value.wrappedValue = nil }
                    )
                }
            }
            if let helper = request.helper {
                HAInputHelperText(helper)
            }
        }
        .sheet(isPresented: $isPicking) { list }
        .alert(words.text("\(Self.picker).text"), isPresented: $isTyping) {
            TextField(words.text("\(Self.picker).text_placeholder"), text: $text)
            Button(words.text("ui.common.cancel"), role: .cancel) {}
            Button(words.text("ui.common.save"), action: writeText)
        }
    }

    // MARK: Chips

    @ViewBuilder
    private func chip(_ item: HADashboardValue, at index: Int, of items: [HADashboardValue]) -> some View {
        let part = notation.part(item)
        let chip = HAInputChip(
            title(part, item),
            action: request.isDisabled ? nil : {
                editedIndex = index
                if case let .text(written) = part {
                    text = written
                    isTyping = true
                } else {
                    isPicking = true
                }
            },
            onRemove: request.isDisabled ? nil : {
                var remaining = items
                remaining.remove(at: index)
                write(remaining)
            }
        )
        if request.isDisabled {
            chip
        } else {
            let order = items.indices.map(String.init)
            chip.haReorderable(order, value: String(index), listID: listID) { moved in
                write(moved.compactMap(Int.init).map { items[$0] })
            }
        }
    }

    private func title(_ part: HADashboardEntityContentPart, _ item: HADashboardValue) -> String {
        switch part {
        case let .text(text):
            "\"\(text)\""
        case let .name(type) where type != .unknown:
            words.text("\(Self.picker).parts.name.\(type.rawValue)")
        case let .state(variant):
            words.text("\(Self.picker).parts.state.\(variant?.replacingOccurrences(of: "-", with: "_") ?? "state")")
        case let .attribute(attribute):
            entity.map { context.presenter.attributeName(attribute, of: $0) } ?? attribute
        case .entityId:
            words.text("\(Self.picker).parts.entity_id")
        case .name, .unknown:
            item["type"]?.stringValue ?? item.stringValue ?? ""
        }
    }

    // MARK: Picking

    private var list: some View {
        let used = Set(items.map(notation.part).enumerated().filter { $0.offset != editedIndex }.map { id($0.element) })
        let choices = choices.filter { !used.contains(id($0.part)) }
        return NavigationStack {
            HAPickerList(
                items: choices.map(\.item) + (kinds.contains(.text) ? [HAPickerItem(
                    id: Self.newText,
                    primary: words.text("\(Self.picker).text"),
                    secondary: words.text("\(Self.picker).text_secondary"),
                    section: kinds.count > 1 ? words.text("\(Self.picker).groups.other") : nil
                )] : []),
                selected: Set(
                    items.enumerated().filter { $0.offset == editedIndex }
                        .map { id(notation.part($0.element)) }
                ),
                allowsCustomValue: kinds.contains(.text) || notation == .words,
                onPick: { picked in
                    pick(picked, part: choices.first { $0.item.id == picked }?.part)
                }
            )
            .navigationTitle(request.label)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton {
                        isPicking = false
                    }
                }
            }
        }
        .haSoftTopEdge()
        .haSystemText()
    }

    private static let newText = "___text___"

    private func pick(_ picked: String, part: HADashboardEntityContentPart?) {
        isPicking = false
        if picked == Self.newText {
            text = ""
            // The alert cannot come up while the sheet it is asked from is on its way down.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { isTyping = true }
            return
        }
        let part = part ?? (notation == .words ? .attribute(picked) : .text(picked))
        guard let item = notation.item(part) else {
            return
        }
        put(item)
    }

    private func writeText() {
        let isBlank = text.trimmingCharacters(in: .whitespaces).isEmpty
        if isBlank {
            // Emptying a text takes it out.
            guard let editedIndex, items.indices.contains(editedIndex) else {
                return
            }
            var remaining = items
            if case .text = notation.part(remaining[editedIndex]) {
                remaining.remove(at: editedIndex)
                write(remaining)
            }
        } else if let item = notation.item(.text(text)) {
            put(item)
        }
    }

    private func put(_ item: HADashboardValue) {
        var changed = items
        if let editedIndex, changed.indices.contains(editedIndex) {
            guard changed[editedIndex] != item else {
                return
            }
            changed[editedIndex] = item
        } else {
            changed.append(item)
        }
        write(changed)
    }

    private func write(_ items: [HADashboardValue]) {
        request.$value.wrappedValue = notation.value(items)
    }

    // MARK: What is offered

    private func id(_ part: HADashboardEntityContentPart) -> String {
        switch part {
        case let .name(type): "name:\(type.rawValue)"
        case let .state(variant): "state:\(variant ?? "")"
        case let .attribute(attribute): "attribute:\(attribute)"
        case .entityId: "entity_id"
        // The same text may be there twice.
        case .text, .unknown: UUID().uuidString
        }
    }

    private var choices: [(item: HAPickerItem, part: HADashboardEntityContentPart)] {
        let entity = entity
        let groups = kinds.filter { $0 != .text && $0 != .unknown }
        func choice(
            _ part: HADashboardEntityContentPart,
            _ kind: HADashboardEntityContentKind,
            _ primary: String,
            _ secondary: String? = nil
        ) -> (HAPickerItem, HADashboardEntityContentPart) {
            (HAPickerItem(
                id: id(part),
                primary: primary,
                secondary: secondary,
                section: groups.count > 1 ? words.text("\(Self.picker).groups.\(kind.rawValue)") : nil
            ), part)
        }
        var choices: [(HAPickerItem, HADashboardEntityContentPart)] = []
        if groups.contains(.name) {
            choices += names.compactMap { type in
                // Without an entity every name is offered; with one, those it has.
                let name = request.contextEntityId.flatMap {
                    context.presenter.name(of: type, entityId: $0, entity: entity)
                }
                guard entity == nil || name != nil else {
                    return nil
                }
                return choice(.name(type), .name, words.text("\(Self.picker).parts.name.\(type.rawValue)"), name)
            }
        }
        if groups.contains(.state) {
            let state = words.text("\(Self.picker).parts.state.state")
            choices.append(choice(.state(variant: nil), .state, state, entity.map(context.presenter.stateText)))
            choices += ["last_changed", "last_updated", "remaining_time", "install_status"]
                .filter { Self.isOffered($0, domain: entity?.domain) }
                .map { choice(.state(variant: $0), .state, words.text("\(Self.picker).parts.state.\($0)")) }
        }
        if groups.contains(.attribute), let entity {
            choices += entity.attributes.dictionary.keys.sorted()
                .filter { !Self.hiddenAttributes.contains($0) }
                .map { attribute in
                    choice(
                        .attribute(attribute),
                        .attribute,
                        context.presenter.attributeName(attribute, of: entity),
                        context.presenter.attributeText(attribute, of: entity)
                    )
                }
        }
        return choices
    }

    /// Only a timer has a time left, and only an update says how its installation goes.
    private static func isOffered(_ variant: String, domain: String?) -> Bool {
        switch variant {
        case "remaining_time": domain == nil || domain == Domain.timer.rawValue
        case "install_status": domain == nil || domain == Domain.update.rawValue
        default: true
        }
    }

    /// `ENTITY_CONTENT_HIDDEN_ATTRIBUTES`: what an entity says of itself for the frontend to read.
    private static let hiddenAttributes: Set<String> = [
        "access_token", "available_modes", "battery_icon", "battery_level", "code_arm_required", "code_format",
        "device_class", "editable", "effect_list", "entity_id", "entity_picture", "event_types", "fan_modes",
        "fan_speed_list", "friendly_name", "frontend_stream_type", "has_date", "has_time", "hvac_modes", "icon",
        "id", "max_color_temp_kelvin", "max_mireds", "max_temp", "max", "min_color_temp_kelvin", "min_mireds",
        "min_temp", "min", "mode", "operation_list", "options", "percentage_step", "precipitation_unit",
        "preset_modes", "pressure_unit", "remaining", "sound_mode_list", "source_list", "state_class", "step",
        "supported_color_modes", "supported_features", "swing_modes", "target_temp_step", "temperature_unit",
        "token", "unit_of_measurement", "visibility_unit", "wind_speed_unit",
    ]
}

#Preview {
    DashboardContentField(
        request: DashboardSelectorRequest(
            selector: .uiEntityContent(HADashboardEntityContentSelector()),
            value: .constant([["type": "name", "name": "entity"], ["type": "text", "text": "in"]]),
            label: "Primary information",
            fieldContext: ["entity_id": "light.kitchen"]
        ),
        notation: .content,
        kinds: HADashboardEntityContentKind.offered
    )
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
