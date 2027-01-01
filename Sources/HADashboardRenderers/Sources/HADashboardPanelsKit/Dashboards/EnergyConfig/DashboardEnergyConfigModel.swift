import HADashboardUIKit
import SwiftUI

/// What the energy configuration's pages share: the configuration as the server keeps it, what
/// the server finds wrong with it, the statistics and forecasts its editors offer, and the saving
/// of it, whole, as the frontend saves it.
@MainActor
final class DashboardEnergyConfigModel<Host: DashboardDashboardsHost>: ObservableObject {
    let host: Host
    @Published private(set) var document: EnergyConfigDocument?
    /// Why the configuration could not be read; `.some(nil)` when the server gave no reason.
    @Published private(set) var failure: String??
    @Published private(set) var validation = EnergyConfigValidation()
    @Published private(set) var statistics: [EnergyStatisticChoice] = []
    /// The entries of the integrations that forecast solar production, by id.
    @Published private(set) var forecastEntries: [(id: String, title: String)] = []
    /// What the server's version lets the configuration keep.
    @Published private(set) var features = EnergyConfigFeatures(serverVersion: nil)
    /// The meters the user does not want suggested; `nil` until they are read.
    @Published private(set) var dismissed: [String]?
    /// Whether the meters to suggest could not be worked out.
    @Published private(set) var hasFailedSuggestions = false
    private(set) var serverVersion: String?
    /// The server's answers as they are, for the diagnostics.
    private(set) var info: HADashboardValue?
    private(set) var validationAnswer: HADashboardValue?
    /// The last saving of the dismissed meters, which the next one builds on.
    private var dismissalSaving: Task<DashboardPanelError?, Never>?

    init(host: Host) {
        self.host = host
    }

    var isAdmin: Bool {
        host.context.hass.user?.isAdmin == true
    }

    func load() async {
        switch await host.dashboards(.energyPreferences) {
        case let .success(value):
            document = EnergyConfigDocument(value: value)
            failure = nil
        case let .failure(error):
            if document == nil {
                failure = .some(error.message)
            }
            return
        }
        serverVersion = try? await host.system(.coreConfiguration).get()["version"]?.stringValue
        features = EnergyConfigFeatures(serverVersion: serverVersion)
        async let validating = host.dashboards(.validateEnergy)
        async let suggesting: Void = loadSuggestions()
        validationAnswer = try? await validating.get()
        validation = EnergyConfigValidation(value: validationAnswer)
        await suggesting
        await loadForecasts()
    }

    /// Reads what the meters to suggest are worked out from: every statistic, and the meters the
    /// user dismissed.
    func loadSuggestions() async {
        async let statisticsAnswer = host.dashboards(.statisticIds(type: nil))
        async let dismissedAnswer = host.dashboards(.userData(.energy))
        let (statisticsResult, dismissedResult) = await (statisticsAnswer, dismissedAnswer)
        statistics = EnergyStatisticChoice.choices(try? statisticsResult.get())
        guard case .success = statisticsResult, case let .success(value) = dismissedResult else {
            dismissed = nil
            hasFailedSuggestions = true
            return
        }
        dismissed = EnergyMeterSuggestion.dismissed(from: value["value"])
        hasFailedSuggestions = false
    }

    /// The meters of a tab that are not in the dashboard yet, and those of them the user
    /// dismissed. None until the dismissed ones are read.
    func suggestions(
        on tab: EnergyConfigTab
    ) -> (offered: [EnergyMeterSuggestion], dismissed: [EnergyMeterSuggestion]) {
        guard isAdmin, let document, let dismissed else {
            return ([], [])
        }
        // The states as they are: the snapshot does not keep a utility meter's `source`.
        let states = host.context.states
        let meters = EnergyMeterSuggestion.suggestions(for: document, statistics: statistics) { entityId, name in
            states.entity(entityId)?.attributes.dictionary[name] as? String
        }
        .filter { $0.tab == tab }
        return (
            meters.filter { !dismissed.contains($0.id) },
            meters.filter { dismissed.contains($0.id) }
        )
    }

    /// Dismisses meters, for this user. What went wrong, when it did.
    func dismiss(_ ids: [String]) async -> DashboardPanelError? {
        await saveDismissed { dismissed, statistics in
            EnergyMeterSuggestion.dismissing(ids, from: dismissed, statistics: statistics)
        }
    }

    /// Has a dismissed meter suggested again. What went wrong, when it did.
    func restore(_ id: String) async -> DashboardPanelError? {
        await saveDismissed { dismissed, statistics in
            EnergyMeterSuggestion.dismissing([], from: dismissed.filter { $0 != id }, statistics: statistics)
        }
    }

    /// Saves the dismissed meters once the saving before it is done, so that neither of two quick
    /// taps undoes the other.
    private func saveDismissed(
        _ change: @escaping ([String], [EnergyStatisticChoice]) -> [String]
    ) async -> DashboardPanelError? {
        let previous = dismissalSaving
        let saving = Task { () -> DashboardPanelError? in
            _ = await previous?.value
            let changed = change(dismissed ?? [], statistics)
            switch await host.dashboards(.saveUserData(.energy, EnergyMeterSuggestion.userData(dismissed: changed))) {
            case .success:
                dismissed = changed
                return nil
            case let .failure(error):
                return error
            }
        }
        dismissalSaving = saving
        return await saving.value
    }

    /// `_fetchSolarForecastConfigEntries`: the service entries of the integrations the server says
    /// forecast solar production.
    func loadForecasts() async {
        info = try? await host.dashboards(.energyInfo).get()
        let domains = info?["solar_forecast_domains"]?.arrayValue?.compactMap(\.stringValue) ?? []
        var entries: [(id: String, title: String)] = []
        for domain in domains {
            guard case let .success(value) = await host.dashboards(.configEntries(domain: domain, types: ["service"])) else {
                continue
            }
            for entry in value.arrayValue ?? [] {
                if let id = entry["entry_id"]?.stringValue {
                    entries.append((id, entry["title"]?.stringValue ?? domain))
                }
            }
        }
        forecastEntries = entries
    }

    /// Saves an editor's item in its place, or as a new one. What went wrong, when it did.
    func save(_ draft: EnergyConfigDraft) async -> DashboardPanelError? {
        guard let document else {
            return DashboardPanelError(message: nil)
        }
        return await store(document.saving(draft.value, in: draft.group, replacing: draft.original))
    }

    /// Removes an item. What went wrong, when it did.
    func remove(_ item: EnergyConfigItem) async -> DashboardPanelError? {
        guard let changed = document?.removing(item) else {
            return nil
        }
        return await store(changed)
    }

    private func store(_ changed: EnergyConfigDocument) async -> DashboardPanelError? {
        switch await host.dashboards(.saveEnergyPreferences(changed.value)) {
        case let .success(saved):
            // The server answers with the configuration as it now keeps it.
            document = saved.objectValue == nil ? changed : EnergyConfigDocument(value: saved)
            if case let .success(value) = await host.dashboards(.validateEnergy) {
                validationAnswer = value
                validation = EnergyConfigValidation(value: value)
            }
            return nil
        case let .failure(error):
            return error
        }
    }

    /// What a statistic is called (`getStatisticLabel`): its entity's name, the name it was
    /// recorded with, or its id.
    func label(ofStatistic id: String) -> String {
        if let name = host.context.hass.states[id]?.attributes["friendly_name"]?.stringValue, !name.isEmpty {
            return name
        }
        return statistics.first { $0.id == id }?.name ?? id
    }

    /// What an item is called: the name it was given, or its statistic's.
    func name(of item: EnergyConfigItem) -> String {
        item.name ?? item.labelStatistic.map(label(ofStatistic:)) ?? item.key
    }

    /// The area a statistic's entity is in, its own or its device's.
    func areaName(ofStatistic id: String) -> String? {
        let hass = host.context.hass
        let entry = hass.entities[id]
        return hass.area(entry?.areaId ?? entry?.deviceId.flatMap { hass.devices[$0]?.areaId })?.name
    }

    /// The statistics a field offers, as a picker's items.
    func statisticItems(unitClasses: [String], deviceClasses: [String], excluding: [String]) -> [HAPickerItem] {
        EnergyStatisticChoice.offered(
            statistics,
            unitClasses: unitClasses,
            deviceClasses: deviceClasses,
            excluding: excluding,
            deviceClassOf: { id in host.context.hass.states[id].map(\.deviceClass) }
        )
        .map { HAPickerItem(id: $0.id, primary: label(ofStatistic: $0.id), secondary: $0.id) }
        .sorted { $0.primary.localizedStandardCompare($1.primary) == .orderedAscending }
    }

    /// The entities a field offers, as a picker's items.
    func entityItems(domains: [String], deviceClass: String?) -> [HAPickerItem] {
        host.context.hass.states.values
            .filter { domains.contains($0.domain) && (deviceClass == nil || $0.deviceClass == deviceClass) }
            .map { state in
                HAPickerItem(
                    id: state.entityId,
                    primary: state.attributes["friendly_name"]?.stringValue ?? state.entityId,
                    secondary: state.entityId
                )
            }
            .sorted { $0.primary.localizedStandardCompare($1.primary) == .orderedAscending }
    }
}
