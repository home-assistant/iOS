import HADashboardUIKit
import SwiftUI

/// The editor of an item of the energy configuration (`ha-energy-editor-page` around the frontend's
/// source, device and fixed cost editors): the statistics it measures with, its name, how its
/// costs are tracked, and for what has them a solar forecast, a state of charge, a capacity, the
/// device it is already counted by, or the period of a fixed cost. Saving stores the whole
/// configuration with the item in its place; an item that exists can be removed, after asking.
///
/// What the frontend's editors offer beyond these fields is kept as the item has it (see
/// ``EnergyConfigField``), and said so.
struct DashboardEnergyConfigEditorPage<Host: DashboardDashboardsHost>: View {
    @Environment(\.dashboardsStrings) private var allStrings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var model: DashboardEnergyConfigModel<Host>
    let group: EnergyConfigGroup
    let item: EnergyConfigItem?
    /// What a new item starts with: a suggested meter in the field it was chosen for.
    var preselected: EnergyConfigDraft?

    @State private var draft: EnergyConfigDraft?
    @State private var costChoices: [String: EnergyConfigCostChoice] = [:]
    @State private var powerType = EnergyPowerType.none
    @State private var batteryMode = EnergyBatteryMode.total
    @State private var usesCapacitySensor = false
    @State private var forecastFlow: DataEntryFlowStart?
    @State private var isSaving = false
    @State private var error: String?
    @State private var isConfirmingLeave = false
    @State private var removing: EnergyConfigItem?
    @State private var notice: DashboardsNotice?

    private var strings: DashboardsEnergyStrings {
        allStrings.energy
    }

    private var siblings: [EnergyConfigItem] {
        model.document?.items(in: group) ?? []
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.three) {
                if let error {
                    HAAlertView(error, alertType: .error)
                }
                if let draft {
                    ForEach(group.fields.filter(shows)) { field in
                        fieldView(field, draft: draft)
                    }
                    if let item, model.isAdmin {
                        Button(strings.card(group).delete, role: .destructive) {
                            removing = item
                        }
                        .buttonStyle(.secondaryNegativeButton)
                        .disabled(isSaving)
                        .modifier(DashboardEnergyConfigRemoval(
                            model: model,
                            item: item,
                            removing: $removing,
                            notice: $notice
                        ) {
                            dismiss()
                        })
                    }
                }
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
            .disabled(isSaving || !model.isAdmin)
        }
        .navigationTitle(item.map(model.name(of:)) ?? strings.card(group).add)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(draft?.isDirty == true)
        .toolbar {
            if draft?.isDirty == true {
                ToolbarItem(placement: .cancellationAction) {
                    Button(allStrings.common.cancel) {
                        isConfirmingLeave = true
                    }
                    .confirmationDialog(
                        strings.unsavedConfirmTitle,
                        isPresented: $isConfirmingLeave,
                        titleVisibility: .visible
                    ) {
                        Button(strings.leave, role: .destructive) {
                            dismiss()
                        }
                        Button(allStrings.common.cancel, role: .cancel) {}
                    } message: {
                        Text(strings.unsavedConfirmText)
                    }
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                if isSaving {
                    ProgressView()
                } else {
                    Button(allStrings.common.save) {
                        Task {
                            await save()
                        }
                    }
                    .disabled(
                        draft?.isDirty != true
                            || draft?.isValid(
                                costChoices: costChoices,
                                powerType: powerType,
                                batteryMode: batteryMode
                            ) != true
                    )
                }
            }
        }
        .modifier(DashboardsNoticeAlert(notice: $notice))
        .dashboardDataEntryFlow(host: model.host, start: $forecastFlow) { step in
            guard let entryId = step?.result?["entry_id"]?.stringValue else {
                return
            }
            draft?.solarForecasts.append(entryId)
            Task {
                await model.loadForecasts()
            }
        }
        .onAppear {
            guard draft == nil else {
                return
            }
            let started = preselected ?? EnergyConfigDraft(group: group, item: item)
            draft = started
            powerType = EnergyPowerConfig.type(of: started.value)
            batteryMode = EnergyBattery.mode(of: started.value)
            usesCapacitySensor = EnergyBattery.usesCapacitySensor(started.value)
            for field in group.fields {
                if case let .cost(keys) = field.kind {
                    costChoices[field.key] = started.costChoice(keys)
                }
            }
        }
    }

    /// A battery measured by direction shows neither its totals nor a single power measurement.
    private func shows(_ field: EnergyConfigField) -> Bool {
        guard group.kind == .battery, batteryMode == .directions else {
            return true
        }
        return field.kind != .power(words: "battery.dialog") && !field.key.hasPrefix("stat_energy_")
    }

    private func setText(_ text: String?, _ key: String) {
        error = nil
        draft?.setText(text, for: key)
    }

    // One arm a kind of field.
    @ViewBuilder
    private func fieldView(_ field: EnergyConfigField, draft: EnergyConfigDraft) -> some View {
        let label = strings.text(field.label)
        let helper = strings.helper(of: field)
        switch field.kind {
        case let .statistic(unitClasses, deviceClasses):
            HAPickerField(
                label: label,
                value: draft.text(field.key).isEmpty ? nil : draft.text(field.key),
                items: model.statisticItems(
                    unitClasses: unitClasses,
                    deviceClasses: deviceClasses,
                    excluding: draft.excludedStatistics(for: field.key, among: siblings)
                ),
                helper: helper,
                isRequired: field.isRequired,
                onChange: { setText($0, field.key) }
            )
        case .name:
            HAInput(
                label: label,
                text: Binding(get: { draft.text(field.key) }, set: { setText($0, field.key) }),
                placeholder: placeholder(draft),
                isRequired: field.isRequired,
                keepsCase: true
            )
        case let .entity(domains, deviceClass):
            HAPickerField(
                label: label,
                value: draft.text(field.key).isEmpty ? nil : draft.text(field.key),
                items: model.entityItems(domains: domains, deviceClass: deviceClass),
                helper: helper,
                onChange: { setText($0, field.key) }
            )
        case let .number(unit):
            HANumberInput(
                label: label,
                value: Binding(
                    get: { draft.value[field.key]?.doubleValue },
                    set: { self.draft?.setNumber($0, for: field.key) }
                ),
                helper: helper,
                mode: .box,
                minimum: 0,
                step: nil,
                unit: unit
            )
        case let .power(words):
            powerField(field, words: words, draft: draft)
        case .batteryMeasurement:
            batteryMeasurementField(field, draft: draft)
        case .capacity:
            capacityField(field, draft: draft)
        case let .cost(keys):
            costField(field, keys: keys, draft: draft)
        case .upstreamDevice:
            HAPickerField(
                label: label,
                value: draft.text(field.key).isEmpty ? nil : draft.text(field.key),
                items: siblings.filter { $0.index != item?.index && !$0.key.isEmpty }.map {
                    HAPickerItem(id: $0.key, primary: model.name(of: $0), secondary: $0.key)
                },
                helper: helper,
                onChange: { setText($0, field.key) }
            )
        case .period:
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                HARadioGroup(
                    label: label,
                    options: EnergyFixedCostPeriod.offered.map {
                        HAChoiceOption(id: $0.rawValue, label: strings.period($0))
                    },
                    selection: Binding(get: { draft.text(field.key) }, set: { setText($0, field.key) })
                )
                if let helper {
                    HAInputHelperText(helper)
                }
            }
        case .solarForecast:
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                HACheckboxList(
                    label: label,
                    options: model.forecastEntries.map { HAChoiceOption(id: $0.id, label: $0.title) },
                    selection: Binding(get: { draft.solarForecasts }, set: { self.draft?.solarForecasts = $0 })
                )
                if let helper {
                    HAInputHelperText(helper)
                }
                // `_addForecast`: the forecast integration is set up, and its entry chosen.
                Button {
                    forecastFlow = .config(handler: Self.forecastHandler)
                } label: {
                    Label(strings.text("solar.dialog.add_forecast"), systemSymbol: .plus)
                }
                .buttonStyle(.secondaryButton)
            }
        }
    }

    /// The integration the frontend sets up for a new forecast.
    private static var forecastHandler: String { "forecast_solar" }

    /// The statistic's own name stands in for a name that is not given.
    private func placeholder(_ draft: EnergyConfigDraft) -> String? {
        let key = group.key(of: draft.value)
        return group.kind == .fixedCost || key.isEmpty ? nil : model.label(ofStatistic: key)
    }

    /// What a battery measures: the choice, and for one measured by direction, each direction's
    /// energy statistic and power sensor.
    @ViewBuilder
    private func batteryMeasurementField(_ field: EnergyConfigField, draft: EnergyConfigDraft) -> some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            HAInputHelperText(strings.helper(of: field) ?? "")
            HARadioGroup(
                label: strings.text(field.label),
                options: EnergyBatteryMode.allCases.map {
                    HAChoiceOption(id: $0.rawValue, label: strings.text("battery.dialog.measurement_\($0.rawValue)"))
                },
                selection: Binding(
                    get: { batteryMode.rawValue },
                    set: { raw in
                        guard let picked = raw.flatMap(EnergyBatteryMode.init(rawValue:)), picked != batteryMode,
                              var changed = self.draft else {
                            return
                        }
                        batteryMode = picked
                        powerType = .none
                        EnergyBattery.set(picked, in: &changed.value)
                        self.draft = changed
                    }
                )
            )
            HAInputHelperText(strings.text("battery.dialog.measurement_\(batteryMode.rawValue)_description"))
            if batteryMode == .directions {
                HAInputHelperText(strings.text("battery.dialog.measurement_directions_helper"))
                ForEach(EnergyBatteryDirection.allCases, id: \.self) { direction in
                    directionFields(direction, draft: draft)
                }
            }
        }
    }

    @ViewBuilder
    private func directionFields(_ direction: EnergyBatteryDirection, draft: EnergyConfigDraft) -> some View {
        let words = "battery.dialog.directions.\(direction.rawValue)"
        let power = EnergyBattery.power(of: direction, in: draft.value)
        HASectionTitle(strings.text("\(words).title"))
        HAPickerField(
            label: strings.text("\(words).energy"),
            value: draft.text(direction.energyKey).isEmpty ? nil : draft.text(direction.energyKey),
            items: model.statisticItems(unitClasses: ["energy"], deviceClasses: [], excluding: []),
            helper: power != nil && draft.text(direction.energyKey).isEmpty
                ? strings.text("battery.dialog.direction_energy_needed")
                : strings.text("battery.dialog.direction_hint"),
            onChange: { picked in
                guard var changed = self.draft else {
                    return
                }
                EnergyBattery.setEnergy(picked, of: direction, in: &changed.value)
                self.draft = changed
            }
        )
        HAPickerField(
            label: strings.text("\(words).power"),
            value: power,
            items: model.statisticItems(unitClasses: ["power"], deviceClasses: [], excluding: []),
            helper: strings.text("\(words).helper", ["unit": strings.units["power"] ?? ""]),
            onChange: { picked in
                guard var changed = self.draft else {
                    return
                }
                EnergyBattery.setPower(picked, of: direction, in: &changed.value)
                self.draft = changed
            }
        )
    }

    /// A battery's capacity: typed in kWh, or read from a sensor.
    @ViewBuilder
    private func capacityField(_ field: EnergyConfigField, draft: EnergyConfigDraft) -> some View {
        let setCapacity = { (sensor: String?, manual: Double?, usesSensor: Bool) in
            guard var changed = self.draft else {
                return
            }
            EnergyBattery.setCapacity(sensor: sensor, manual: manual, usesSensor: usesSensor, in: &changed.value)
            self.draft = changed
        }
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            HARadioGroup(
                label: strings.text(field.label),
                options: [
                    HAChoiceOption(id: false, label: strings.text("battery.dialog.capacity_manual")),
                    HAChoiceOption(id: true, label: strings.text("battery.dialog.capacity_use_sensor")),
                ],
                selection: Binding(
                    get: { usesCapacitySensor },
                    set: { picked in
                        guard let picked, picked != usesCapacitySensor else {
                            return
                        }
                        usesCapacitySensor = picked
                        setCapacity(nil, nil, picked)
                    }
                )
            )
            if usesCapacitySensor {
                HAPickerField(
                    label: strings.text("battery.dialog.capacity_sensor"),
                    value: draft.text("entity_capacity").isEmpty ? nil : draft.text("entity_capacity"),
                    items: model.entityItems(domains: ["sensor"], deviceClass: nil),
                    helper: strings.text("battery.dialog.capacity_sensor_helper"),
                    onChange: { setCapacity($0, nil, true) }
                )
            } else {
                HANumberInput(
                    label: strings.text(field.label),
                    value: Binding(
                        get: { draft.value["capacity"]?.doubleValue },
                        set: { setCapacity(nil, $0, false) }
                    ),
                    helper: strings.helper(of: field),
                    mode: .box,
                    minimum: 0,
                    step: nil,
                    unit: "kWh"
                )
            }
        }
    }

    /// How power is measured (`ha-energy-power-config`): the choice, then the sensors it needs.
    @ViewBuilder
    private func powerField(_ field: EnergyConfigField, words: String, draft: EnergyConfigDraft) -> some View {
        let sensors = EnergyPowerConfig.sensors(of: draft.value)
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            HARadioGroup(
                label: strings.text(field.label),
                options: EnergyPowerType.allCases.map {
                    HAChoiceOption(id: $0.rawValue, label: strings.text("\(words).type_\($0.rawValue)"))
                },
                selection: Binding(
                    get: { powerType.rawValue },
                    set: { raw in
                        guard let picked = raw.flatMap(EnergyPowerType.init(rawValue:)), picked != powerType else {
                            return
                        }
                        powerType = picked
                        setPower(picked, sensors)
                    }
                )
            )
            if let helper = strings.helper(of: field) {
                HAInputHelperText(helper)
            }
            ForEach(powerType.keys, id: \.self) { key in
                HAPickerField(
                    label: strings.text(powerLabel(key, words: words)),
                    value: sensors[key],
                    items: model.statisticItems(unitClasses: ["power"], deviceClasses: [], excluding: []),
                    helper: powerHelper(key, words: words),
                    isRequired: true,
                    onChange: { picked in
                        var changed = sensors
                        changed[key] = picked
                        setPower(powerType, changed)
                    }
                )
            }
        }
    }

    private func powerLabel(_ key: String, words: String) -> String {
        switch key {
        case "stat_rate_from": "\(words).power_from"
        case "stat_rate_to": "\(words).power_to"
        default: "\(words).power"
        }
    }

    private func powerHelper(_ key: String, words: String) -> String? {
        switch key {
        case "stat_rate": strings.text("\(words).power_helper", ["unit": strings.units["power"] ?? ""])
        case "stat_rate_inverted": strings.text("\(words).type_inverted_description")
        default: nil
        }
    }

    private func setPower(_ type: EnergyPowerType, _ sensors: [String: String]) {
        guard var changed = draft else {
            return
        }
        error = nil
        EnergyPowerConfig.set(type, sensors: sensors, in: &changed.value)
        draft = changed
    }

    /// How costs are tracked: the choice, then the one field the choice needs.
    @ViewBuilder
    private func costField(_ field: EnergyConfigField, keys: EnergyConfigCostKeys, draft: EnergyConfigDraft)
        -> some View {
        let choice = costChoices[field.key] ?? draft.costChoice(keys)
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            HARadioGroup(
                label: strings.text(field.label),
                options: keys.choices.map {
                    HAChoiceOption(id: $0.rawValue, label: strings.costChoice($0, keys: keys))
                },
                selection: Binding(
                    get: { choice.rawValue },
                    set: { raw in
                        guard let picked = raw.flatMap(EnergyConfigCostChoice.init(rawValue:)), picked != choice,
                              var changed = self.draft else {
                            return
                        }
                        costChoices[field.key] = picked
                        keys.set(picked, value: nil, in: &changed.value)
                        self.draft = changed
                    }
                )
            )
            if let helper = strings.helper(of: field) {
                HAInputHelperText(helper)
            }
            switch choice {
            case .none:
                EmptyView()
            case .statistic:
                if let statistic = keys.statistic {
                    HAPickerField(
                        label: strings.costLabel(choice, keys: keys),
                        value: draft.text(statistic).isEmpty ? nil : draft.text(statistic),
                        items: model.statisticItems(unitClasses: [], deviceClasses: [], excluding: []),
                        isRequired: true,
                        onChange: { set(keys, .statistic, $0.map(HADashboardValue.string)) }
                    )
                }
            case .entity:
                HAPickerField(
                    label: strings.costLabel(choice, keys: keys),
                    value: draft.text(keys.entity).isEmpty ? nil : draft.text(keys.entity),
                    items: model.entityItems(domains: ["sensor", "input_number"], deviceClass: nil),
                    isRequired: true,
                    onChange: { set(keys, .entity, $0.map(HADashboardValue.string)) }
                )
            case .number:
                HANumberInput(
                    label: strings.costLabel(choice, keys: keys),
                    value: Binding(
                        get: { draft.value[keys.number]?.doubleValue },
                        set: { set(keys, .number, $0.map(HADashboardValue.number)) }
                    ),
                    helper: keys == .fixedAmount ? strings.text("fixed_costs.dialog.amount_number_helper") : nil,
                    mode: .box,
                    step: nil,
                    unit: model.host.currency,
                    isRequired: true
                )
            }
        }
    }

    private func set(_ keys: EnergyConfigCostKeys, _ choice: EnergyConfigCostChoice, _ value: HADashboardValue?) {
        guard var changed = draft else {
            return
        }
        error = nil
        keys.set(choice, value: value, in: &changed.value)
        draft = changed
    }

    private func save() async {
        guard let draft else {
            return
        }
        isSaving = true
        defer { isSaving = false }
        if let failure = await model.save(draft) {
            error = strings.saveFailed(failure.message ?? allStrings.common.unknownError)
        } else {
            // Nothing is unsaved any more, so the page leaves without asking.
            self.draft = nil
            dismiss()
        }
    }
}

#Preview {
    let host = DashboardPanelsPreviewHost()
    return NavigationStack {
        DashboardEnergyConfigEditorPage(
            model: DashboardEnergyConfigModel(host: host),
            group: EnergyConfigGroup(tab: .electricity, kind: .solar),
            item: nil
        )
    }
    .environmentObject(host.context)
}
