import SwiftUI

/// One or several small records, each with fields of its own: `ha-selector-object`. A row for each
/// with what it is called, edited in a sheet. A record whose fields are not named is written as it
/// is stored.
struct DashboardObjectField: View {
    @EnvironmentObject private var context: DashboardContext
    @State private var draft: DashboardObjectDraft?
    let request: DashboardSelectorRequest
    let options: HADashboardValue

    private var words: DashboardFrontendWords { context.strings.form.words }
    private var isMultiple: Bool { options["multiple"]?.boolValue == true }

    /// The record's fields: `{value: {selector: {number: {}}, required: true}}`.
    private var fields: [HADashboardFormField] {
        let written = options["fields"]?.objectValue ?? [:]
        // An object has no order of its own once it is read; a schema that means one gives it.
        let order = options["field_order"]?.stringArrayValue ?? written.keys.sorted()
        return order.compactMap { name in
            written[name].flatMap { field in
                var field = field.objectValue ?? [:]
                field["name"] = .string(name)
                return HADashboardFormField(.object(field))
            }
        }
    }

    private var items: [HADashboardValue] {
        switch request.value {
        case let .array(items): items
        case nil, .null: []
        case let .some(value): [value]
        }
    }

    var body: some View {
        if fields.isEmpty {
            DashboardJSONField(
                label: request.label,
                helper: request.helper,
                value: request.$value,
                isRequired: request.isRequired,
                isDisabled: request.isDisabled
            )
        } else {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                Text(request.markedLabel)
                    .haFont(.system(size: 14))
                    .haTextStyle(.primary)
                HASortableRows(
                    count: items.count,
                    isDisabled: request.isDisabled || !isMultiple,
                    name: { title(items[$0]) },
                    onMove: { from, to in write(items.moving(from: from, to: to)) },
                    row: { row(at: $0) }
                )
                if isMultiple || items.isEmpty {
                    Button(words.text("ui.common.add")) {
                        draft = DashboardObjectDraft(index: nil, data: HADashboardFormField.initialData(for: fields))
                    }
                    .buttonStyle(.haCompact(appearance: .plain))
                    .disabled(request.isDisabled)
                }
                if let helper = request.helper {
                    HAInputHelperText(helper)
                }
            }
            .sheet(item: $draft) { draft in
                DashboardObjectSheet(
                    title: request.label,
                    isNew: draft.index == nil,
                    fields: fields,
                    data: draft.data,
                    words: words,
                    label: label,
                    localize: request.localize
                ) { data in
                    var changed = items
                    if let index = draft.index, changed.indices.contains(index) {
                        changed[index] = .object(data)
                    } else {
                        changed.append(.object(data))
                    }
                    write(changed)
                }
            }
        }
    }

    private func row(at index: Int) -> some View {
        let item = items[index]
        return HStack(spacing: 0) {
            HAListItemText(headline: title(item), supportingText: subtitle(item))
                .frame(maxWidth: .infinity, alignment: .leading)
            HAIconButton(icon: .pencilIcon, label: words.text("ui.common.edit")) {
                draft = DashboardObjectDraft(index: index, data: item.objectValue ?? [:])
            }
            HAIconButton(icon: .deleteIcon, label: words.text("ui.common.delete")) {
                var changed = items
                changed.remove(at: index)
                write(changed)
            }
        }
        .disabled(request.isDisabled)
    }

    private func write(_ items: [HADashboardValue]) {
        request.$value.wrappedValue = items.isEmpty ? nil : isMultiple ? .array(items) : items[0]
    }

    // MARK: Words

    private func label(_ field: HADashboardFormField) -> String {
        if let key = options["translation_key"]?.stringValue,
           let word = request.localize("\(key).fields.\(field.name).name")
           ?? request.localize("\(key).fields.\(field.name)") {
            return word
        }
        return field.raw["label"]?.stringValue ?? field.name
    }

    private func title(_ item: HADashboardValue) -> String {
        guard let name = options["label_field"]?.stringValue else {
            return fields.compactMap { text(item[$0.name]) }.joined(separator: " · ")
        }
        return text(item[name]) ?? ""
    }

    private func subtitle(_ item: HADashboardValue) -> String? {
        options["description_field"]?.stringValue.flatMap { text(item[$0]) }
    }

    private func text(_ value: HADashboardValue?) -> String? {
        switch value {
        case let .string(text): text.isEmpty ? nil : text
        case let .number(number): context.presenter.number(number)
        case let .array(items): items.compactMap { text($0) }.joined(separator: ", ")
        default: nil
        }
    }
}

#Preview {
    DashboardObjectField(
        request: DashboardSelectorRequest(
            selector: .object(options: .object([:])),
            value: .constant([["from": 0, "color": "green"], ["from": 60, "color": "red"]]),
            label: "Segments"
        ),
        options: [
            "multiple": true,
            "label_field": "from",
            "description_field": "color",
            "fields": ["from": ["selector": ["number": ["mode": "box"]]], "color": ["selector": ["ui_color": [:]]]],
        ]
    )
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
