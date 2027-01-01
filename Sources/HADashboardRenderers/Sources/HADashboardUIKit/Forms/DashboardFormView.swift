import SwiftUI

/// A form drawn from its schema: the frontend's `ha-form`. Each field in order, those whose
/// `visible` does not hold left out, each with what the server said was wrong with it above it,
/// its words from the caller, sections folding away with their fields' values under their name.
///
/// The words are the caller's because they are the flow's: a config flow, an options flow and a
/// repair each look them up in their own part of the server's translations.
public struct DashboardFormView: View {
    @EnvironmentObject private var context: DashboardContext
    @Binding private var data: [String: HADashboardValue]
    private let fields: [HADashboardFormField]
    private let errors: [String: String]
    private let section: String?
    private let isDisabled: Bool
    private let formContext: [String: HADashboardValue]
    private let label: (HADashboardFormField, String?) -> String
    private let helper: (HADashboardFormField, String?) -> String?
    private let error: (String) -> String
    private let localize: (String) -> String?

    /// - Parameters:
    ///   - errors: What the server said was wrong, by field, as its error codes.
    ///   - formContext: What the caller knows that the fields read, beside the form's own values: a
    ///     card's feature reads the card's entity as `filter_entity`.
    ///   - label: What a field is called, given the section it is in.
    ///   - helper: What a field is for, given the section it is in.
    ///   - error: What an error code says.
    ///   - localize: The words of a selector's translation key.
    public init(
        fields: [HADashboardFormField],
        data: Binding<[String: HADashboardValue]>,
        errors: [String: String] = [:],
        isDisabled: Bool = false,
        formContext: [String: HADashboardValue] = [:],
        label: @escaping (HADashboardFormField, String?) -> String = { field, _ in field.name },
        helper: @escaping (HADashboardFormField, String?) -> String? = { _, _ in nil },
        error: @escaping (String) -> String = { $0 },
        localize: @escaping (String) -> String? = { _ in nil }
    ) {
        self.init(
            fields: fields,
            data: data,
            errors: errors,
            section: nil,
            isDisabled: isDisabled,
            formContext: formContext,
            label: label,
            helper: helper,
            error: error,
            localize: localize
        )
    }

    private init(
        fields: [HADashboardFormField],
        data: Binding<[String: HADashboardValue]>,
        errors: [String: String],
        section: String?,
        isDisabled: Bool,
        formContext: [String: HADashboardValue],
        label: @escaping (HADashboardFormField, String?) -> String,
        helper: @escaping (HADashboardFormField, String?) -> String?,
        error: @escaping (String) -> String,
        localize: @escaping (String) -> String?
    ) {
        self.fields = fields
        _data = data
        self.errors = errors
        self.section = section
        self.isDisabled = isDisabled
        self.formContext = formContext
        self.label = label
        self.helper = helper
        self.error = error
        self.localize = localize
    }

    public var body: some View {
        DashboardFieldStack(spacing: DesignSystem.Spaces.three) {
            // Sections often have no name, and one may be there twice: the place tells them apart.
            ForEach(
                fields.enumerated().filter { HADashboardFormVisibility.isVisible($0.element.visible, data: data) },
                id: \.offset
            ) { _, field in
                DashboardFieldStack(spacing: DesignSystem.Spaces.one) {
                    if let code = errors[field.name] {
                        HAAlertView(error(code), alertType: .error)
                    }
                    fieldView(field)
                }
            }
        }
    }

    private func binding(_ field: HADashboardFormField) -> Binding<HADashboardValue?> {
        Binding(
            get: { data[field.name] },
            set: { data[field.name] = $0 }
        )
    }

    /// What the field reads of the form around it: the values its `context` names, and what the
    /// caller knows.
    private func fieldContext(_ field: HADashboardFormField) -> [String: HADashboardValue] {
        formContext.merging(field.context.compactMapValues { data[$0] }) { _, new in new }
    }

    /// The fields of a section, bound to its own values or, flattened, to the form's.
    private func sectionForm(
        _ field: HADashboardFormField,
        fields: [HADashboardFormField]? = nil
    ) -> DashboardFormView {
        DashboardFormView(
            fields: fields ?? field.children,
            data: field.isFlattened ? $data : Binding(
                get: { data[field.name]?.objectValue ?? [:] },
                set: { data[field.name] = .object($0) }
            ),
            errors: errors,
            section: field.isFlattened ? section : field.name,
            isDisabled: isDisabled || field.isDisabled,
            formContext: formContext,
            label: label,
            helper: helper,
            error: error,
            localize: localize
        )
    }

    // The one switch from a field's kind to its view.
    @ViewBuilder
    private func fieldView(_ field: HADashboardFormField) -> some View {
        let label = label(field, section)
        let helper = helper(field, section)
        let isDisabled = isDisabled || field.isDisabled
        switch field.kind {
        case let .selector(selector):
            DashboardSelectorView(
                selector: selector,
                value: binding(field),
                label: label,
                helper: helper,
                isRequired: field.isRequired,
                isDisabled: isDisabled,
                fieldContext: fieldContext(field),
                placeholder: field.isRequired ? nil : field.defaultValue,
                localize: localize
            )
        case let .string(format, _):
            DashboardSelectorView(
                selector: .text(HADashboardTextSelector(
                    type: format.map { HADashboardTextSelectorType(rawValue: $0) ?? .text },
                    suffix: field.suffix
                )),
                value: binding(field),
                label: label,
                helper: helper,
                isRequired: field.isRequired,
                isDisabled: isDisabled
            )
        case let .integer(minimum, maximum):
            DashboardSelectorView(
                selector: .number(HADashboardNumberSelector(
                    minimum: minimum,
                    maximum: maximum,
                    mode: .box,
                    unit: field.suffix
                )),
                value: binding(field),
                label: label,
                helper: helper,
                isRequired: field.isRequired,
                isDisabled: isDisabled
            )
        case .float:
            DashboardSelectorView(
                selector: .number(HADashboardNumberSelector(step: nil, mode: .box, unit: field.suffix)),
                value: binding(field),
                label: label,
                helper: helper,
                isRequired: field.isRequired,
                isDisabled: isDisabled
            )
        case .boolean:
            HACheckboxList(
                label: nil,
                options: [HAChoiceOption(id: field.name, label: label)],
                selection: Binding(
                    get: { data[field.name]?.boolValue == true ? [field.name] : [] },
                    set: { data[field.name] = .bool(!$0.isEmpty) }
                ),
                isDisabled: isDisabled
            )
            if let helper {
                HAInputHelperText(helper)
            }
        case let .select(options):
            DashboardSelectorView(
                selector: .select(HADashboardSelectSelector(options: options, mode: .dropdown)),
                value: binding(field),
                label: label,
                helper: helper,
                isRequired: field.isRequired,
                isDisabled: isDisabled
            )
        case let .multiSelect(options):
            // `ha-form-multi_select` lists a few options as checkboxes and opens a list for more.
            DashboardSelectorView(
                selector: .select(HADashboardSelectSelector(options: options, isMultiple: true)),
                value: binding(field),
                label: label,
                helper: helper,
                isRequired: field.isRequired,
                isDisabled: isDisabled
            )
        case .positiveTimePeriodDict:
            DashboardSelectorView(
                selector: .duration(HADashboardDurationSelector()),
                value: binding(field),
                label: label,
                helper: helper,
                isRequired: field.isRequired,
                isDisabled: isDisabled
            )
        case let .constant(value):
            HAListItemText(headline: label, supportingText: value)
        case .divider:
            Divider()
        case .grid:
            sectionForm(field)
        case .optionalActions:
            DashboardOptionalActionsView(
                fields: field.children,
                data: field.isFlattened ? data : data[field.name]?.objectValue ?? [:],
                isDisabled: isDisabled,
                label: { self.label($0, section) },
                content: { sectionForm(field, fields: $0) }
            )
        case let .expandable(_, title, icon, isExpanded, _):
            HAFormExpandable(
                title: title ?? label,
                description: helper,
                icon: icon.map { MaterialDesignIcons(serversideValueNamed: $0, fallback: .cogIcon) },
                isExpanded: isExpanded
            ) {
                sectionForm(field)
            }
        case .unknown:
            HAAlertView(String(format: context.strings.form.fieldUnavailable, label), alertType: .info)
        }
    }
}

#Preview {
    ScrollView {
        DashboardFormView(
            fields: HADashboardFormField.fields([
                ["name": "host", "type": "string", "required": true],
                ["name": "port", "type": "integer", "default": 1883],
                ["name": "password", "type": "string", "format": "password"],
                ["name": "discovery", "type": "boolean"],
                ["name": "advanced", "type": "expandable", "schema": [
                    ["name": "keepalive", "selector": ["number": ["min": 15, "max": 300]]],
                ]],
            ]),
            data: .constant(["port": 1883]),
            errors: ["host": "cannot_connect"]
        )
        .padding()
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
