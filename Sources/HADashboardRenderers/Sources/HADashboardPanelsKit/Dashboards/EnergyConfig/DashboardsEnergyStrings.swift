import Foundation
import HADashboardUIKit

/// The words of the energy configuration (`ui.panel.config.energy.*`) and of what the server finds
/// wrong with it (`component.energy.issues.*`). They are kept by the frontend's own keys, since the
/// editors name their fields' words by key: a host translates by handing in its own dictionaries.
public struct DashboardsEnergyStrings: Sendable {
    /// The words by their key under `ui.panel.config.energy`: `solar.dialog.header`.
    public var words: [String: String] = DashboardsEnergyStrings.englishWords
    /// What an issue is called and what it says, by its type.
    public var issues: [String: (title: String, description: String)] = DashboardsEnergyStrings.englishIssues
    /// `ui.panel.config.common.learn_more`.
    public var learnMore = "Learn more"
    /// `ui.panel.config.automation.editor.unsaved_confirm_title`.
    public var unsavedConfirmTitle = "Leave editor?"
    /// `ui.panel.config.automation.editor.unsaved_confirm_text`.
    public var unsavedConfirmText = "Unsaved changes will be lost."
    /// `ui.panel.config.automation.editor.leave.leave`.
    public var leave = "Leave"
    /// `ui.panel.energy.setup.next`.
    public var setupNext = "Next"
    /// `ui.panel.energy.setup.back`.
    public var setupBack = "Back"
    /// `ui.panel.energy.setup.done`.
    public var setupDone = "Show me my energy dashboard!"
    /// `ui.panel.energy.setup.step`.
    public var setupStep: @Sendable (_ step: Int, _ steps: Int) -> String = { "Step \($0) of \($1)" }
    /// `ui.panel.energy.setup.no_statistics_selected_title`.
    public var setupNothingSelectedTitle = "No statistics selected"
    /// `ui.panel.energy.setup.no_statistics_selected_description`.
    public var setupNothingSelectedDescription =
        "You must select at least one statistic to finish setting up your Energy dashboard."
    /// `ui.panel.config.devices.download_diagnostics`.
    public var downloadDiagnostics = "Download diagnostics"
    /// `ui.panel.config.common.retry` of the suggestions that could not be worked out.
    public var retry = "Retry"
    /// `suggestions.title`.
    public var suggestionsTitle: @Sendable (_ count: Int) -> String = {
        $0 == 1 ? "1 meter isn't in your energy dashboard yet" : "\($0) meters aren't in your energy dashboard yet"
    }

    /// The units a statistic picker's helper lists, by unit class, for a server that is not asked
    /// (`sensor/device_class_convertible_units`).
    public var units: [String: String] = [
        "energy": "Wh, kWh, MWh, GWh, cal, kcal, Mcal, Gcal, J, kJ, MJ, GJ",
        "power": "mW, W, kW, MW, GW, TW, BTU/h",
        "volume": "L, mL, gal, fl. oz., m³, ft³, CCF, MCF",
        "volume_flow_rate": "m³/h, m³/min, m³/s, ft³/min, L/h, L/min, L/s, gal/h, gal/min, gal/d, mL/s",
    ]

    public init() {}

    /// The words of a key; the key itself when there are none, so a missing word shows.
    public func text(_ key: String) -> String {
        words[key] ?? key
    }

    /// The words of a key with its `{name}` placeholders filled in.
    public func text(_ key: String, _ placeholders: [String: String]) -> String {
        Self.fill(text(key), with: placeholders)
    }

    static func fill(_ text: String, with placeholders: [String: String]) -> String {
        placeholders.reduce(text) { $0.replacingOccurrences(of: "{\($1.key)}", with: $1.value) }
    }

    /// `suggestions.show_dismissed`.
    public func showDismissedMeters(_ count: Int) -> String {
        text("suggestions.show_dismissed", ["count": String(count)])
    }

    /// What a meter can be added as.
    public func slot(_ slot: EnergySuggestionSlot) -> String {
        text("suggestions.slots.\(slot.rawValue)")
    }

    /// `save_config_failed`.
    public func saveFailed(_ error: String) -> String {
        text("save_config_failed", ["error": error])
    }

    /// What a field says under itself, the units it takes written in.
    public func helper(of field: EnergyConfigField) -> String? {
        guard let key = field.helper else {
            return nil
        }
        var unit = ""
        if case let .statistic(unitClasses, _) = field.kind {
            unit = unitClasses.compactMap { units[$0] }.joined(separator: ", ")
        }
        return text(key, ["unit": unit])
    }

    /// The words of a card: its title, what it is about, and its buttons.
    public func card(_ group: EnergyConfigGroup) -> (title: String, sub: String, add: String, delete: String) {
        let key: String
        let add: String
        let delete: String
        switch group.kind {
        case .grid: (key, add, delete) = ("grid", "add_connection", "delete_connection")
        case .solar: (key, add, delete) = ("solar", "add_solar_production", "delete_solar_production")
        case .home: (key, add, delete) = ("home", "add_home_meter", "remove_home_meter")
        case .battery: (key, add, delete) = ("battery", "add_battery_system", "delete_battery_system")
        case .gas: (key, add, delete) = ("gas", "add_gas_source", "delete_gas_source")
        case .water: (key, add, delete) = ("water", "add_water_source", "delete_water_source")
        case .heat: (key, add, delete) = ("heat", "add_heat_source", "delete_heat_source")
        case .fixedCost: (key, add, delete) = ("fixed_costs", "add_fixed_cost", "delete_fixed_cost")
        case .device, .unknown:
            switch group.tab {
            case .gas: key = "device_consumption_gas"
            case .water: key = "device_consumption_water"
            case .heat: key = "device_consumption_heat"
            case .electricity, .unknown: key = "device_consumption"
            }
            return (text("\(key).title"), text("\(key).sub"), text("\(key).add_device"), text("delete_source"))
        }
        return (text("\(key).title"), text("\(key).sub"), text("\(key).\(add)"), text("\(key).\(delete)"))
    }

    /// The title of a card's editor.
    public func editorTitle(_ group: EnergyConfigGroup) -> String {
        switch group.kind {
        case .device:
            switch group.tab {
            case .gas: text("device_consumption_gas.dialog.header")
            case .water: text("device_consumption_water.dialog.header")
            case .heat: text("device_consumption_heat.dialog.header")
            case .electricity, .unknown: text("device_consumption.dialog.header")
            }
        case .fixedCost: text("fixed_costs.dialog.header")
        default: text("\(group.kind.rawValue).dialog.header")
        }
    }

    /// The name of a way to track costs, for a field of a card.
    public func costChoice(_ choice: EnergyConfigCostChoice, keys: EnergyConfigCostKeys) -> String {
        switch keys {
        case .compensation:
            switch choice {
            case .none: text("grid.dialog.no_compensation_tracking")
            case .statistic: text("grid.dialog.compensation_stat")
            case .entity: text("grid.dialog.compensation_entity")
            case .number: text("grid.dialog.compensation_number")
            }
        case .fixedAmount:
            choice == .entity ? text("fixed_costs.dialog.amount_entity") : text("fixed_costs.dialog.amount_number")
        default:
            switch choice {
            case .none: text("grid.dialog.no_cost_tracking")
            case .statistic: text("grid.dialog.cost_stat")
            case .entity: text("grid.dialog.cost_entity")
            case .number: text("grid.dialog.cost_number")
            }
        }
    }

    /// The label of the field a way to track costs needs.
    public func costLabel(_ choice: EnergyConfigCostChoice, keys: EnergyConfigCostKeys) -> String {
        switch keys {
        case .compensation:
            switch choice {
            case .none: ""
            case .statistic: text("grid.dialog.compensation_stat_label")
            case .entity: text("grid.dialog.compensation_entity_label")
            case .number: text("grid.dialog.compensation_number_label")
            }
        case .fixedAmount:
            choice == .entity
                ? text("fixed_costs.dialog.amount_entity_label")
                : text("fixed_costs.dialog.amount_number_label")
        default:
            switch choice {
            case .none: ""
            case .statistic: text("grid.dialog.cost_stat_label")
            case .entity: text("grid.dialog.cost_entity_label")
            case .number: text("grid.dialog.cost_number_label")
            }
        }
    }

    public func period(_ period: EnergyFixedCostPeriod) -> String {
        text("fixed_costs.dialog.period_\(period.rawValue)")
    }

    /// What an issue is called; its type when the server's words for it are not known.
    public func title(of issue: EnergyConfigIssue) -> String {
        issues[issue.type]?.title ?? issue.type
    }

    /// What an issue says, its placeholders filled in.
    public func description(of issue: EnergyConfigIssue) -> String {
        Self.fill(issues[issue.type]?.description ?? "", with: issue.placeholders)
    }
}
