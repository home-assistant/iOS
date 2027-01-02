import HAKit
import SwiftUI

/// One field of a form drawn for its selector: the frontend's `ha-selector`, which picks the
/// `ha-selector-<type>` element a selector's type is drawn by. Each is the design system's field
/// for it; the entities, devices, areas and floors it offers are the dashboard's context's, the
/// labels and entries those of `\.dashboardSelectorSources`.
///
/// The value is the one the server is sent, as the frontend writes it. What `\.dashboardSelectorViews`
/// draws comes first, for the selectors whose editor is a page of the host's own; those nobody draws
/// (actions, conditions, triggers…) are edited as their JSON.
public struct DashboardSelectorView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardSelectorSources) private var sources
    @Environment(\.dashboardSelectorViews) private var views
    private let request: DashboardSelectorRequest

    private var selector: HADashboardSelector { request.selector }
    private var label: String { request.label }
    private var helper: String? { request.helper }
    private var isRequired: Bool { request.isRequired }
    private var isDisabled: Bool { request.isDisabled }
    private var localize: (String) -> String? { request.localize }
    private var value: HADashboardValue? {
        get { request.value }
        nonmutating set { request.$value.wrappedValue = newValue }
    }

    public init(request: DashboardSelectorRequest) {
        self.request = request
    }

    /// - Parameters:
    ///   - localize: The words of a selector's translation key (`<key>.options.<value>`), the
    ///     server's for the form's integration; `nil` when it has none.
    ///   - fieldContext: What the form around the field knows that the field reads.
    public init(
        selector: HADashboardSelector,
        value: Binding<HADashboardValue?>,
        label: String,
        helper: String? = nil,
        isRequired: Bool = false,
        isDisabled: Bool = false,
        fieldContext: [String: HADashboardValue] = [:],
        placeholder: HADashboardValue? = nil,
        localize: @escaping (String) -> String? = { _ in nil }
    ) {
        self.init(request: DashboardSelectorRequest(
            selector: selector,
            value: value,
            label: label,
            helper: helper,
            isRequired: isRequired,
            isDisabled: isDisabled,
            fieldContext: fieldContext,
            placeholder: placeholder,
            localize: localize
        ))
    }

    public var body: some View {
        if let view = views.view(request) {
            view
        } else {
            field
        }
    }

    // The one switch from a selector to its field.
    @ViewBuilder
    private var field: some View {
        switch selector {
        case let .text(text):
            textField(text)
        case let .number(number):
            numberField(number)
        case .boolean:
            HASwitchField(
                label: label,
                helper: helper,
                isOn: Binding(
                    get: { value?.boolValue ?? request.placeholder?.boolValue ?? false },
                    set: { value = .bool($0) }
                ),
                isDisabled: isDisabled
            )
        case let .select(select), let .buttonToggle(select):
            selectField(select)
        case let .time(noSecond):
            HATimeInput(
                value: Binding(
                    get: { DashboardSelectorValues.time(value) },
                    set: { value = DashboardSelectorValues.timeValue($0) }
                ),
                label: label,
                helper: helper,
                required: isRequired,
                disabled: isDisabled,
                enableSecond: !noSecond,
                format: .twentyFour
            )
        case .date:
            HADateInput(
                value: Binding(
                    get: { DashboardSelectorValues.date(value) },
                    set: { value = DashboardSelectorValues.dateValue($0) }
                ),
                label: label,
                helper: helper,
                disabled: isDisabled,
                required: isRequired,
                canClear: !isRequired
            )
            .environment(\.timeZone, DashboardSelectorValues.calendar.timeZone)
        case .datetime:
            HADateTimeInput(
                value: Binding(
                    get: { DashboardSelectorValues.dateTime(value) },
                    set: { value = DashboardSelectorValues.dateTimeValue($0) }
                ),
                label: label,
                helper: helper,
                isRequired: isRequired,
                isDisabled: isDisabled
            )
            .environment(\.calendar, DashboardSelectorValues.calendar)
            .environment(\.timeZone, DashboardSelectorValues.calendar.timeZone)
        case let .duration(duration):
            durationField(duration)
        case .colorRGB:
            HAColorInput(
                label: label,
                value: Binding(
                    get: { value?.arrayValue?.compactMap(\.intValue) },
                    set: { value = $0.map { .array($0.map { .number(Double($0)) }) } }
                ),
                helper: helper,
                isDisabled: isDisabled
            )
        case let .colorTemp(colorTemp):
            HAColorTemperatureInput(
                label: label,
                value: Binding(get: { value?.doubleValue }, set: { value = $0.map(HADashboardValue.number) }),
                helper: helper,
                minimum: colorTemp.minimum,
                maximum: colorTemp.maximum,
                isMired: colorTemp.unit != .kelvin,
                unit: colorTemp.unit == .kelvin ? "K" : "mired",
                isDisabled: isDisabled
            )
        case let .icon(placeholder):
            HAIconPicker(
                label: label,
                value: value?.stringValue,
                helper: helper,
                placeholder: placeholder ?? entityIcon,
                isRequired: isRequired,
                isDisabled: isDisabled,
                onChange: { value = $0.map(HADashboardValue.string) }
            )
        case let .entity(entity):
            pickerField(items: entityItems(entity), isMultiple: entity.isMultiple)
        case let .device(device):
            pickerField(items: deviceItems(device), isMultiple: device.isMultiple)
        case let .area(place):
            pickerField(items: areaItems, isMultiple: place.isMultiple)
        case let .floor(place):
            pickerField(items: floorItems, isMultiple: place.isMultiple)
        case let .label(isMultiple):
            pickerField(items: labelItems, isMultiple: isMultiple)
        case let .configEntry(integration):
            pickerField(items: configEntryItems(integration), isMultiple: false)
        case let .target(target):
            HATargetPicker(
                label: label,
                value: DashboardSelectorValues.target(value),
                items: [
                    .floor: floorItems,
                    .area: areaItems,
                    .label: labelItems,
                    .device: deviceItems(HADashboardDeviceSelector(filters: target.deviceFilters)),
                    .entity: entityItems(HADashboardEntitySelector(filters: target.entityFilters)),
                ],
                kindTitle: kindTitle,
                helper: helper,
                isDisabled: isDisabled,
                onChange: { value = DashboardSelectorValues.targetValue($0) }
            )
        case let .attribute(entityIds, hideAttributes):
            pickerField(
                items: attributeItems(entityIds.isEmpty ? contextEntityIds : entityIds, hidden: hideAttributes),
                isMultiple: false,
                custom: true
            )
        case let .state(state):
            pickerField(
                items: stateItems(state),
                isMultiple: state.isMultiple,
                custom: true,
                reorders: state.reorder
            )
        case let .language(languages, nativeName, _):
            pickerField(items: languageItems(languages, nativeName: nativeName), isMultiple: false)
        case let .country(countries, _):
            pickerField(items: countryItems(countries), isMultiple: false)
        case .timezone:
            pickerField(
                items: TimeZone.knownTimeZoneIdentifiers.map { HAPickerItem(id: $0, primary: $0) },
                isMultiple: false
            )
        case let .constant(constant, constantLabel, _):
            HAListItemText(headline: label, supportingText: constantLabel ?? constant.stringValue)
        case let .qrCode(data, _, _):
            HAQRCode(data: data)
                .frame(maxWidth: 200)
        case let .choose(choices, translationKey):
            chooseField(choices, translationKey: translationKey)
        case .template:
            HATextArea(
                label: label,
                text: Binding(get: { value?.stringValue ?? "" }, set: { value = .string($0) }),
                isRequired: isRequired,
                isDisabled: isDisabled
            )
        case let .uiAction(options):
            DashboardActionField(request: request, options: options)
        case let .uiColor(options):
            DashboardColorField(request: request, options: options)
        case let .theme(includeDefault):
            DashboardThemeField(request: request, includesDefault: includeDefault)
        case .navigation:
            DashboardNavigationField(request: request)
        case let .uiTimeFormat(dateOnly):
            DashboardTimeFormatField(request: request, isDateOnly: dateOnly)
        case .uiClockTimeFormat:
            DashboardClockTimeFormatField(request: request)
        case .uiClockDateFormat:
            DashboardClockDateFormatField(request: request)
        case let .period(options):
            DashboardPeriodField(request: request, options: options)
        case .media:
            DashboardMediaField(request: request)
        case let .object(options):
            DashboardObjectField(request: request, options: options)
        case .uiEntityContent, .entityName, .uiStateContent:
            contentField
        case let .statistic(_, isMultiple):
            pickerField(items: statisticItems, isMultiple: isMultiple, custom: true)
        case let .assistPipeline(includeLastUsed):
            pickerField(items: pipelineItems(includeLastUsed: includeLastUsed), isMultiple: false, custom: true)
        case let .location(options):
            DashboardLocationField(request: request, options: options)
        case .action, .condition, .trigger, .numericThreshold, .automationBehavior,
             .unitOfMeasurement, .selector, .areasDisplay, .uiCardFeatures, .uiCondition:
            jsonField
        case .addon, .app, .backupLocation, .conversationAgent, .deviceClass, .serialPort, .stateClass, .stt, .tts,
             .ttsVoice:
            // What these offer is read from the server by the frontend's own pickers; the value is
            // typed as the server takes it.
            pickerField(
                items: value?.stringValue.map { [HAPickerItem(id: $0, primary: $0)] } ?? [],
                isMultiple: false,
                custom: true
            )
        case let .unknown(type, _) where type == DashboardActionField.performAction:
            performActionField
        case .file, .unknown:
            DashboardFieldStack(spacing: DesignSystem.Spaces.half) {
                HAAlertView(String(format: context.strings.form.fieldUnavailable, label), alertType: .info)
                if let helper {
                    HAInputHelperText(helper)
                }
            }
        }
    }

    // MARK: What the form around the field knows

    /// The entities the form around the field is about: `filter_entity`.
    private var contextEntityIds: [String] {
        request.fieldContext["filter_entity"]?.stringArrayValue
            ?? request.fieldContext["filter_entity"]?.stringValue.map { [$0] } ?? []
    }

    /// The icon the field's entity has while none is picked: `icon_entity`.
    private var entityIcon: String? {
        guard let entityId = request.fieldContext["icon_entity"]?.stringValue,
              let entity = context.states.entity(entityId) else {
            return nil
        }
        return entity.attributes.dictionary["icon"] as? String
            ?? "mdi:" + context.presenter.icon(entityId: entityId, entity: entity).name
            .replacingOccurrences(of: "_", with: "-")
    }

    // MARK: What a line about an entity says

    @ViewBuilder
    private var contentField: some View {
        switch selector {
        case let .uiEntityContent(content):
            let entityId = request.contextEntityId ?? content.entityId
            DashboardContentField(
                request: request(about: entityId),
                notation: .content,
                kinds: content.kinds,
                defaultParts: defaultParts(content.defaultContent, entityId: entityId)
            )
        case let .entityName(entityId, allowsCustom):
            let entityId = request.contextEntityId ?? entityId
            DashboardContentField(
                request: request(about: entityId),
                notation: .name,
                kinds: allowsCustom ? [.name, .text] : [.name],
                defaultParts: defaultParts(.name, entityId: entityId)
            )
        case let .uiStateContent(entityId, allowsName, _):
            DashboardContentField(
                request: request(about: request.contextEntityId ?? entityId),
                notation: .words,
                kinds: allowsName ? [.name, .state, .attribute] : [.state, .attribute]
            )
        default:
            EmptyView()
        }
    }

    private func request(about entityId: String?) -> DashboardSelectorRequest {
        DashboardSelectorRequest(
            selector: selector,
            value: request.$value,
            label: label,
            helper: helper,
            isRequired: isRequired,
            isDisabled: isDisabled,
            fieldContext: entityId.map { ["entity_id": .string($0)] } ?? [:],
            localize: localize
        )
    }

    private func defaultParts(
        _ content: HADashboardEntityContentDefault?,
        entityId: String?
    ) -> [HADashboardEntityContentPart] {
        switch content {
        case .name:
            context.presenter.defaultNameParts(entityId: entityId)
        case .state:
            entityId.map { id in
                DashboardEntityPresenter.defaultStateParts(forDomain: DashboardEntityState.domain(of: id))
            } ?? [.state(variant: nil)]
        case .unknown, nil:
            []
        }
    }

    /// An action to perform without the form of the automations' editor: its name, and what is
    /// handed to it as it is stored.
    private var performActionField: some View {
        DashboardFieldStack(spacing: DesignSystem.Spaces.two) {
            DashboardSelectorView(
                selector: .text(HADashboardTextSelector(autocomplete: "off")),
                value: Binding(
                    get: { value?["perform_action"] ?? value?["service"] },
                    set: { newValue in
                        var action = value?.objectValue ?? [:]
                        action["service"] = nil
                        action["perform_action"] = newValue
                        value = .object(action)
                    }
                ),
                label: label,
                isDisabled: isDisabled
            )
            ForEach(["target", "data"], id: \.self) { key in
                DashboardJSONField(
                    label: key.capitalized,
                    helper: nil,
                    value: Binding(
                        // `service_data` is the older name of the data.
                        get: { value?[key] ?? (key == "data" ? value?["service_data"] : nil) },
                        set: { newValue in
                            var action = value?.objectValue ?? [:]
                            if key == "data" {
                                action["service_data"] = nil
                            }
                            action[key] = newValue
                            value = .object(action)
                        }
                    ),
                    isRequired: false,
                    isDisabled: isDisabled
                )
            }
        }
    }

    private var statisticItems: [HAPickerItem] {
        guard case let .statistic(deviceClass, _) = selector else {
            return []
        }
        return sources.statistics.compactMap { statistic in
            let entity = context.states.entity(statistic.id)
            if let deviceClass, entity?.attributes.dictionary["device_class"] as? String != deviceClass {
                return nil
            }
            return HAPickerItem(
                id: statistic.id,
                primary: entity.map { context.presenter.name(entityId: statistic.id, entity: $0) }
                    ?? statistic.name ?? statistic.id,
                secondary: statistic.id,
                icon: entity.map { context.presenter.icon(entityId: statistic.id, entity: $0) } ?? .chartLineIcon
            )
        }
    }

    private func pipelineItems(includeLastUsed: Bool) -> [HAPickerItem] {
        let words = context.strings.form.words
        let base = "ui.components.pipeline-picker"
        let preferred = sources.pipelines.first { $0.id == sources.preferredPipelineId }?.name ?? ""
        // Without its name the frontend's "Preferred assistant ({preferred})" ends in empty brackets.
        var items = [HAPickerItem(
            id: "preferred",
            primary: words.text("\(base).preferred", ["preferred": preferred]).replacingOccurrences(of: " ()", with: "")
        )]
        if includeLastUsed {
            items.insert(HAPickerItem(id: "last_used", primary: words.text("\(base).last_used")), at: 0)
        }
        return items + sources.pipelines.map { pipeline in
            HAPickerItem(id: pipeline.id, primary: pipeline.name, secondary: pipeline.language)
        }
    }

    // MARK: Text and numbers

    private func textField(_ text: HADashboardTextSelector) -> some View {
        DashboardFieldStack(spacing: DesignSystem.Spaces.half) {
            if text.isMultiple {
                HAMultiPickerField(
                    label: label,
                    values: DashboardSelectorValues.list(value),
                    items: [],
                    allowsCustomValue: true,
                    isDisabled: isDisabled,
                    onChange: { value = .array($0.map(HADashboardValue.string)) }
                )
            } else if text.isMultiline {
                HATextArea(
                    label: label,
                    text: stringBinding,
                    placeholder: text.placeholder,
                    isRequired: isRequired,
                    isDisabled: isDisabled
                )
            } else {
                HAInput(
                    label: label,
                    text: stringBinding,
                    prefix: text.prefix,
                    suffix: text.suffix,
                    placeholder: text.placeholder,
                    isRequired: isRequired,
                    keepsCase: Self.keepsCase(text),
                    type: Self.inputType(text.type),
                    isDisabled: isDisabled
                )
            }
            if let helper {
                HAInputHelperText(helper)
            }
        }
    }

    /// Whether a text is taken as typed, neither capitalised nor corrected: an address, an e-mail
    /// or a password, and what a form says is filled in from what the device knows or not at all
    /// (`autocomplete`, as a username or an id is), which the keyboard has no business rewriting.
    static func keepsCase(_ text: HADashboardTextSelector) -> Bool {
        switch text.type {
        case .password, .email, .url: return true
        default: break
        }
        guard let autocomplete = text.autocomplete?.lowercased() else {
            return false
        }
        return !["on", "name", "given-name", "family-name", "nickname", "organization"].contains(autocomplete)
    }

    /// The design system's input type for a text selector's HTML one; the frontend's date and time
    /// pickers are typed as text.
    static func inputType(_ type: HADashboardTextSelectorType?) -> HAInputType {
        switch type {
        case .password: .password
        case .email: .email
        case .url: .url
        case .tel: .tel
        case .search: .search
        case .number: .number
        case .text, .date, .month, .week, .time, .datetimeLocal, .color, .unknown, nil: .text
        }
    }

    private var stringBinding: Binding<String> {
        Binding(
            get: { value?.stringValue ?? "" },
            set: { value = $0.isEmpty && !isRequired ? nil : .string($0) }
        )
    }

    private func numberField(_ number: HADashboardNumberSelector) -> some View {
        let unit = number.unit.map { unit in
            number.translationKey.flatMap { localize("\($0).unit_of_measurement.\(unit)") } ?? unit
        }
        return HANumberInput(
            label: label,
            value: Binding(get: { value?.doubleValue }, set: { value = $0.map(HADashboardValue.number) }),
            helper: helper,
            mode: number.isBox ? .box : .slider,
            minimum: number.minimum,
            maximum: number.maximum,
            step: number.step,
            unit: unit,
            placeholder: request.placeholder?.doubleValue,
            isRequired: isRequired,
            isDisabled: isDisabled
        )
    }

    private func durationField(_ duration: HADashboardDurationSelector) -> some View {
        let parsed = DashboardSelectorValues.duration(value)
        return HADurationInput(
            value: Binding(
                get: { DashboardSelectorValues.duration(value).components },
                set: {
                    value = DashboardSelectorValues.durationValue(
                        $0,
                        isNegative: DashboardSelectorValues.duration(value).isNegative,
                        selector: duration
                    )
                }
            ),
            isNegative: Binding(
                get: { parsed.isNegative },
                set: {
                    value = DashboardSelectorValues.durationValue(
                        DashboardSelectorValues.duration(value).components,
                        isNegative: $0,
                        selector: duration
                    )
                }
            ),
            label: label,
            helper: helper,
            required: isRequired,
            disabled: isDisabled,
            enableDay: duration.enableDay,
            enableSecond: duration.enableSecond,
            enableMillisecond: duration.enableMillisecond,
            allowNegative: duration.allowNegative
        )
    }

    // MARK: Choices

    /// The options with the words of the selector's translation key, sorted when it asks.
    private func options(_ select: HADashboardSelectSelector) -> [HADashboardSelectOption] {
        let options = select.options.map { option in
            guard let key = select.translationKey, let label = localize("\(key).options.\(option.value)") else {
                return option
            }
            return HADashboardSelectOption(
                value: option.value,
                label: label,
                description: option.description ?? localize("\(key).options_description.\(option.value)"),
                isDisabled: option.isDisabled
            )
        }
        return select.sort
            ? options.sorted { $0.label.localizedStandardCompare($1.label) == .orderedAscending }
            : options
    }

    @ViewBuilder
    private func selectField(_ select: HADashboardSelectSelector) -> some View {
        let options = options(select)
        let chosen = value?.stringValue ?? request.placeholder?.stringValue
        // A menu has no way to show one that cannot be picked: only one that already was stays.
        let offered = options.filter { option in
            !option.isDisabled || option.value == value?.stringValue
                || DashboardSelectorValues.list(value).contains(option.value)
        }
        DashboardFieldStack(spacing: DesignSystem.Spaces.half) {
            switch select.resolvedMode {
            case .list where select.isMultiple:
                HACheckboxList(
                    label: label,
                    options: options.map { HAChoiceOption(id: $0.value, label: $0.label, isDisabled: $0.isDisabled) },
                    selection: Binding(
                        get: { DashboardSelectorValues.list(value) },
                        set: { value = .array($0.map(HADashboardValue.string)) }
                    ),
                    isDisabled: isDisabled
                )
            case .list:
                HARadioGroup(
                    label: label,
                    options: options.map { HAChoiceOption(id: $0.value, label: $0.label, isDisabled: $0.isDisabled) },
                    selection: Binding(
                        get: { chosen },
                        set: { value = $0.map(HADashboardValue.string) }
                    ),
                    isDisabled: isDisabled
                )
            case .box:
                Text(label)
                    .haFont(.system(size: 14))
                HASelectBox(
                    options: options.map {
                        HASelectBoxOption(
                            id: $0.value,
                            label: $0.label,
                            description: $0.description,
                            isDisabled: $0.isDisabled
                        )
                    },
                    selection: Binding(
                        get: { chosen },
                        set: { value = $0.map(HADashboardValue.string) }
                    ),
                    maxColumns: select.boxMaxColumns ?? 1,
                    isDisabled: isDisabled
                )
            case .dropdown, .unknown:
                if select.isMultiple || select.allowsCustomValue {
                    pickerField(
                        items: offered.map { HAPickerItem(id: $0.value, primary: $0.label, secondary: $0.description) },
                        isMultiple: select.isMultiple,
                        custom: select.allowsCustomValue,
                        showsHelper: false,
                        reorders: select.reorder,
                        refused: Set(options.filter(\.isDisabled).map(\.value))
                    )
                } else {
                    // `ha-selector-select` can be cleared unless a value is required, which only a
                    // card's own form is known to mean: a flow's fields always say so.
                    HASelect(
                        label: request.markedLabel,
                        options: offered.map { HASelectOption(id: $0.value, title: $0.label) }
                            +
                            (
                                isRequired || chosen == nil || offered
                                    .contains { $0.value.isEmpty } ? [] : [HASelectOption(
                                        id: "",
                                        title: "—"
                                    )]
                            ),
                        selection: Binding(
                            get: { chosen ?? "" },
                            set: { value = $0.isEmpty && !offered.contains { $0.value.isEmpty } ? nil : .string($0) }
                        )
                    )
                    .disabled(isDisabled)
                }
            }
            if let helper {
                HAInputHelperText(helper)
            }
        }
    }

    private func chooseField(_ choices: [String: HADashboardSelector], translationKey: String?) -> some View {
        let keys = choices.keys.sorted()
        let active = value?["active_choice"]?.stringValue ?? keys.first ?? ""
        return DashboardFieldStack(spacing: DesignSystem.Spaces.one) {
            HASelect(
                label: label,
                options: keys.map { key in
                    HASelectOption(id: key, title: translationKey.flatMap { localize("\($0).choices.\(key)") } ?? key)
                },
                selection: Binding(
                    get: { active },
                    set: { key in
                        var object = value?.objectValue ?? [:]
                        object["active_choice"] = .string(key)
                        value = .object(object)
                    }
                )
            )
            .disabled(isDisabled)
            if let choice = choices[active] {
                DashboardSelectorView(
                    selector: choice,
                    value: Binding(
                        get: { value?[active] },
                        set: { newValue in
                            var object = value?.objectValue ?? [:]
                            object["active_choice"] = .string(active)
                            object[active] = newValue
                            value = .object(object)
                        }
                    ),
                    label: label,
                    helper: helper,
                    isRequired: isRequired,
                    isDisabled: isDisabled,
                    localize: localize
                )
            }
        }
    }

    // MARK: Pickers

    private func pickerField(
        items: [HAPickerItem],
        isMultiple: Bool,
        custom: Bool = false,
        showsHelper: Bool = true,
        reorders: Bool = false,
        // What cannot be picked, by writing it either. One that already is stays.
        refused: Set<String> = []
    ) -> some View {
        Group {
            if isMultiple {
                HAMultiPickerField(
                    label: label,
                    values: DashboardSelectorValues.list(value),
                    items: items,
                    helper: showsHelper ? helper : nil,
                    allowsCustomValue: custom,
                    allowsReordering: reorders,
                    isDisabled: isDisabled,
                    onChange: { picked in
                        let before = DashboardSelectorValues.list(value)
                        let taken = picked.filter { !refused.contains($0) || before.contains($0) }
                        value = .array(taken.map(HADashboardValue.string))
                    }
                )
            } else {
                HAPickerField(
                    label: label,
                    value: value?.stringValue,
                    items: items,
                    helper: showsHelper ? helper : nil,
                    unknownItemText: context.strings.form.unknownItem,
                    allowsCustomValue: custom,
                    isRequired: isRequired,
                    isDisabled: isDisabled,
                    onChange: { picked in
                        if let picked, refused.contains(picked), picked != value?.stringValue {
                            return
                        }
                        value = picked.map(HADashboardValue.string)
                    }
                )
            }
        }
    }

    private func kindTitle(_ kind: HATargetKind) -> String {
        let strings = context.strings.form
        return switch kind {
        case .floor: strings.targetFloor
        case .area: strings.targetArea
        case .label: strings.targetLabel
        case .device: strings.targetDevice
        case .entity: strings.targetEntity
        }
    }

    /// The entities the selector offers, as the frontend's entity picker lists them: by name, with
    /// their device's or area's name under.
    private func entityItems(_ selector: HADashboardEntitySelector) -> [HAPickerItem] {
        let hass = context.hass
        return context.states.snapshot.all
            .filter { entity in
                let attributes = entity.attributes.dictionary
                return selector.offers(
                    entityId: entity.entityId,
                    deviceClass: attributes["device_class"] as? String,
                    integration: hass.entities[entity.entityId]?.platform,
                    supportedFeatures: (attributes["supported_features"] as? NSNumber)?.intValue ?? 0,
                    unit: attributes["unit_of_measurement"] as? String
                )
            }
            .map { entity in
                let entry = hass.entities[entity.entityId]
                let device = entry?.deviceId.flatMap { hass.devices[$0] }
                let areaId = entry?.areaId ?? device?.areaId
                let area = areaId.flatMap { id in hass.areas.first { $0.areaId == id }?.name }
                return HAPickerItem(
                    id: entity.entityId,
                    primary: context.presenter.name(entityId: entity.entityId, entity: entity),
                    secondary: [device?.displayName, area].compactMap { $0 }.joined(separator: " · "),
                    icon: context.presenter.icon(entityId: entity.entityId, entity: entity),
                    searchTerms: [entity.entityId]
                )
            }
            .sorted { $0.primary.localizedStandardCompare($1.primary) == .orderedAscending }
    }

    /// The devices the selector offers: those with an entity its entity filters let through, when
    /// it has any. What the device registry holds of a device's make is not in the context, so the
    /// device filters are not applied.
    private func deviceItems(_ selector: HADashboardDeviceSelector) -> [HAPickerItem] {
        let hass = context.hass
        let entityDevices: Set<String>? = selector.entityFilters.isEmpty ? nil : Set(
            entityItems(HADashboardEntitySelector(filters: selector.entityFilters))
                .compactMap { hass.entities[$0.id]?.deviceId }
        )
        return hass.devices.values
            .filter { device in !device.isService && entityDevices.map { $0.contains(device.id) } ?? true }
            .compactMap { device in
                device.displayName.map { name in
                    HAPickerItem(
                        id: device.id,
                        primary: name,
                        secondary: device.areaId.flatMap { id in hass.areas.first { $0.areaId == id }?.name },
                        icon: .devicesIcon
                    )
                }
            }
            .sorted { $0.primary.localizedStandardCompare($1.primary) == .orderedAscending }
    }

    private var areaItems: [HAPickerItem] {
        let floors = context.hass.floors
        return context.hass.areas.map { area in
            HAPickerItem(
                id: area.areaId,
                primary: area.name,
                secondary: area.floorId.flatMap { id in floors.first { $0.floorId == id }?.name },
                icon: area.icon.map { MaterialDesignIcons(serversideValueNamed: $0, fallback: .textureBoxIcon) }
                    ?? .textureBoxIcon
            )
        }
    }

    private var floorItems: [HAPickerItem] {
        context.hass.floors.map { floor in
            HAPickerItem(
                id: floor.floorId,
                primary: floor.name,
                icon: MaterialDesignIcons(serversideValueNamed: floor.displayIcon, fallback: .homeFloorAIcon)
            )
        }
    }

    private var labelItems: [HAPickerItem] {
        sources.labels.map { label in
            HAPickerItem(
                id: label.labelId,
                primary: label.name,
                secondary: label.description,
                icon: label.icon
                    .map { MaterialDesignIcons(serversideValueNamed: $0, fallback: .labelIcon) } ?? .labelIcon
            )
        }
    }

    private func configEntryItems(_ integration: String?) -> [HAPickerItem] {
        sources.configEntries
            .filter { entry in integration.map { entry.domain == $0 } ?? true }
            .map { entry in
                HAPickerItem(
                    id: entry.entryId,
                    primary: entry.title,
                    secondary: context.presenter.integrationName(entry.domain)
                )
            }
    }

    /// The attributes of the selector's entity, by their names.
    private func attributeItems(_ entityIds: [String], hidden: [String]) -> [HAPickerItem] {
        guard let entity = entityIds.first.flatMap(context.states.entity) else {
            return []
        }
        return entity.attributes.dictionary.keys.sorted()
            .filter { !hidden.contains($0) }
            .map { HAPickerItem(id: $0, primary: context.presenter.attributeName($0, of: entity), secondary: $0) }
    }

    /// The states the selector's entities can be in, or the values of one of their attributes:
    /// those all of them share.
    private func stateItems(_ selector: HADashboardStateSelector) -> [HAPickerItem] {
        let entityIds = selector.entityIds.isEmpty ? contextEntityIds : selector.entityIds
        let attribute = selector.attribute ?? request.fieldContext["filter_attribute"]?.stringValue
        let entities = entityIds.compactMap(context.states.entity)
        let extra = selector.extraOptions.map { HAPickerItem(id: $0.value, primary: $0.label) }
        guard let first = entities.first else {
            return extra
        }
        let zones = context.states.snapshot.all
            .filter { $0.domain == "zone" && $0.entityId != "zone.home" }
            .map { context.presenter.name(entityId: $0.entityId, entity: $0) }
        var states = DashboardEntityStates.states(of: first, attribute: attribute, zones: zones)
        for entity in entities.dropFirst() {
            let others = Set(DashboardEntityStates.states(of: entity, attribute: attribute, zones: zones))
            states.removeAll { !others.contains($0) }
        }
        return extra + states.filter { !selector.hiddenStates.contains($0) }.map { state in
            HAPickerItem(
                id: state,
                primary: attribute.map { context.presenter.attributeText($0, of: first, value: state) }
                    ?? context.presenter.stateName(state, of: first)
            )
        }
    }

    private func languageItems(_ languages: [String], nativeName: Bool) -> [HAPickerItem] {
        let codes = languages.isEmpty ? Locale.LanguageCode.isoLanguageCodes.map(\.identifier) : languages
        return codes.map { code in
            let locale = nativeName ? Locale(identifier: code) : Locale.current
            return HAPickerItem(id: code, primary: locale.localizedString(forIdentifier: code) ?? code, secondary: code)
        }
        .sorted { $0.primary.localizedStandardCompare($1.primary) == .orderedAscending }
    }

    private func countryItems(_ countries: [String]) -> [HAPickerItem] {
        let codes = countries.isEmpty ? Locale.Region.isoRegions.map(\.identifier).filter { $0.count == 2 } : countries
        return codes.map { code in
            HAPickerItem(
                id: code,
                primary: Locale.current.localizedString(forRegionCode: code) ?? code,
                secondary: code
            )
        }
        .sorted { $0.primary.localizedStandardCompare($1.primary) == .orderedAscending }
    }

    // MARK: JSON

    private var jsonField: some View {
        DashboardJSONField(
            label: label,
            helper: helper,
            value: request.$value,
            isRequired: isRequired,
            isDisabled: isDisabled
        )
    }
}

#Preview {
    ScrollView {
        VStack(spacing: DesignSystem.Spaces.two) {
            DashboardSelectorView(
                selector: .text(HADashboardTextSelector(type: .url)),
                value: .constant("http://192.168.1.20"),
                label: "Host",
                helper: "The address of the device.",
                isRequired: true
            )
            DashboardSelectorView(
                selector: .number(HADashboardNumberSelector(minimum: 0, maximum: 100, unit: "%")),
                value: .constant(40),
                label: "Brightness"
            )
            DashboardSelectorView(selector: .boolean, value: .constant(true), label: "Enabled")
            DashboardSelectorView(
                selector: .select(HADashboardSelectSelector(options: [
                    HADashboardSelectOption(value: "auto", label: "Automatic"),
                    HADashboardSelectOption(value: "manual", label: "Manual"),
                ])),
                value: .constant("auto"),
                label: "Mode"
            )
            DashboardSelectorView(
                selector: .entity(HADashboardEntitySelector()),
                value: .constant("light.kitchen"),
                label: "Entity"
            )
        }
        .padding()
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
