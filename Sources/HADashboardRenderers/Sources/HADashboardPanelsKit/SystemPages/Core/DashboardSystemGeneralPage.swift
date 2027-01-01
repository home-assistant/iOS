import HADashboardUIKit
import SwiftUI

/// The home information page of Home Assistant's settings (`ha-config-section-general`), with
/// every card the frontend has: the home's name, its location (the home zone on a map, edited in
/// the zone's own editor at `/config/zone/edit/zone.home`), and the regional settings: time zone,
/// elevation, unit system, currency, country and language. Each card is saved by its own button,
/// as the frontend's are (`config/core/update`).
///
/// Changing the unit system offers to update the sensors' units and asks before it does. When the
/// settings are written in `configuration.yaml` the page says so and nothing can be changed.
public struct DashboardSystemGeneralPage<Host: DashboardSystemPagesHost>: View {
    @Environment(\.haRadii) private var radii
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Environment(\.locale) private var locale
    @Environment(\.dashboardPanelNow) private var now
    @Environment(\.dashboardConfigDestination) private var destination
    @Environment(\.systemPagesDrawsMaps) private var drawsMaps
    @Environment(\.openURL) private var openURL
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<CoreConfiguration>.loading
    @State private var name = ""
    @State private var timeZone: String?
    @State private var elevation = ""
    @State private var unitSystem: String? = CoreUnitSystem.metric.rawValue
    @State private var updateUnits = true
    @State private var currency: String?
    @State private var country: String?
    @State private var language: String?
    @State private var nameButton = HAProgressButtonState.idle
    @State private var regionButton = HAProgressButtonState.idle
    @State private var isConfirmingUnits = false
    @State private var error: String?

    /// `/config/zone/edit/zone.home`: where the frontend's Edit button goes.
    static var editLocationPath: String { "/config/zone/edit/zone.home" }
    /// Where the frontend sends who looks for a currency's code.
    static var currencyCodesURL: String { "https://en.wikipedia.org/wiki/ISO_4217#Active_codes" }

    public init(host: Host) {
        self.host = host
    }

    private var strings: DashboardSystemStrings {
        panelStrings.system
    }

    private var core: SystemPagesCoreStrings {
        pagesStrings.core
    }

    public var body: some View {
        Group {
            switch state {
            case let .loaded(configuration):
                form(configuration)
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            }
        }
        .haInsetListPage()
        .navigationTitle(strings.generalTitle)
        .navigationBarTitleDisplayMode(.large)
        .task {
            await load()
        }
    }

    private func form(_ configuration: CoreConfiguration) -> some View {
        let canEdit = !configuration.isConfiguredInYAML
        return ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.three) {
                if let error {
                    HAAlertView(error, alertType: .error)
                }
                if !canEdit {
                    HAAlertView(strings.generalEditRequiresStorage)
                }
                nameCard(canEdit: canEdit)
                locationCard(canEdit: canEdit)
                regionCard(configuration, canEdit: canEdit)
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollDismissesKeyboard(.interactively)
        .refreshable {
            await load()
        }
        .alert(core.generalUpdateUnitsConfirmTitle, isPresented: $isConfirmingUnits) {
            Button(core.generalUpdateUnitsConfirmUpdate) {
                Task {
                    await saveRegion(configuration)
                }
            }
            Button(panelStrings.cancelLabel, role: .cancel) {}
        } message: {
            Text(core.generalUpdateUnitsConfirmText)
        }
    }

    // MARK: The cards

    private func nameCard(canEdit: Bool) -> some View {
        let isDisabled = nameButton == .inProgress || !canEdit
        return SystemPagesFormSection(strings.generalHomeName) {
            HAInput(label: strings.generalName, text: $name, isDisabled: isDisabled)
            HAProgressButton(core.save, state: nameButton) {
                Task {
                    await saveName()
                }
            }
            .disabled(isDisabled)
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }

    private func locationCard(canEdit: Bool) -> some View {
        SystemPagesFormSection(strings.generalLocation) {
            if drawsMaps, #available(iOS 17.0, *), let home = homeZone {
                HAMap(places: [home])
                    .frame(height: 200)
                    .clipShape(RoundedRectangle(cornerRadius: radii(12), style: .continuous))
                    .allowsHitTesting(false)
            }
            editLocation
                .disabled(!canEdit)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }

    /// The frontend's Edit button: the zone's editor when the host draws it, pushed; otherwise it
    /// says the editor has no native version yet.
    @ViewBuilder
    private var editLocation: some View {
        if let page = destination(Self.editLocationPath) {
            NavigationLink {
                page
            } label: {
                Text(core.edit)
            }
            .buttonStyle(.primaryQuietButton)
        } else {
            Button(core.edit) {
                host.presentUnavailable(strings.generalLocation)
            }
            .buttonStyle(.primaryQuietButton)
        }
    }

    /// The home zone as the map draws it, when the server has one (`"zone.home" in states`).
    private var homeZone: HAMapPlace? {
        guard let zone = host.context.states.entity("zone.home"),
              let latitude = zone.attributes.dictionary["latitude"] as? Double,
              let longitude = zone.attributes.dictionary["longitude"] as? Double else {
            return nil
        }
        return HAMapPlace(
            id: "zone.home",
            name: name,
            label: name,
            latitude: latitude,
            longitude: longitude,
            radius: zone.attributes.dictionary["radius"] as? Double,
            isZone: true,
            icon: .homeIcon
        )
    }

    private func regionCard(_ configuration: CoreConfiguration, canEdit: Bool) -> some View {
        let isDisabled = regionButton == .inProgress || !canEdit
        return SystemPagesFormSection(strings.generalRegion) {
            HAPickerField(
                label: strings.generalTimeZone,
                value: timeZone,
                items: DashboardGeneralPickerItems.timeZones(locale: locale, at: now ?? Date()),
                isDisabled: isDisabled
            ) { picked in
                // The frontend's picker has no clear button: a time zone stays picked.
                timeZone = picked ?? timeZone
            }
            HAInput(
                label: strings.generalElevation,
                text: $elevation,
                suffix: strings.generalElevationMeters,
                type: .number,
                isDisabled: isDisabled
            )
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                Text(strings.generalUnitSystem)
                HASelectBox(
                    options: [
                        HASelectBoxOption(
                            id: CoreUnitSystem.metric.rawValue,
                            label: strings.generalMetricExample,
                            description: strings.generalUnitSystemMetric
                        ),
                        HASelectBoxOption(
                            id: CoreUnitSystem.usCustomary.rawValue,
                            label: strings.generalUSCustomaryExample,
                            description: strings.generalUnitSystemUSCustomary
                        ),
                    ],
                    selection: $unitSystem,
                    isDisabled: isDisabled
                )
                if unitSystemChanged(from: configuration) {
                    HASwitchField(
                        label: core.generalUpdateUnitsLabel,
                        helper: "\(core.generalUpdateUnitsText1) \(core.generalUpdateUnitsText2)\n\n"
                            + core.generalUpdateUnitsText3,
                        isOn: $updateUnits,
                        isDisabled: regionButton == .inProgress
                    )
                }
            }
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                HAPickerField(
                    label: strings.generalCurrency,
                    value: currency,
                    items: DashboardGeneralPickerItems.currencies(locale: locale),
                    isDisabled: isDisabled
                ) { currency = $0 }
                if let url = URL(string: Self.currencyCodesURL) {
                    Button(core.generalFindCurrencyValue) {
                        openURL(url)
                    }
                    .haFont(.footnote)
                }
            }
            HAPickerField(
                label: strings.generalCountry,
                value: country,
                items: DashboardGeneralPickerItems.countries(locale: locale),
                isDisabled: isDisabled
            ) { country = $0 }
            HAPickerField(
                label: strings.generalLanguage,
                value: language,
                items: DashboardGeneralPickerItems.languages,
                isDisabled: isDisabled
            ) { language = $0 }
            HAProgressButton(core.save, state: regionButton) {
                if unitSystemChanged(from: configuration), updateUnits {
                    isConfirmingUnits = true
                } else {
                    Task {
                        await saveRegion(configuration)
                    }
                }
            }
            .disabled(isDisabled)
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }

    // MARK: What the page does

    private func unitSystemChanged(from configuration: CoreConfiguration) -> Bool {
        unitSystem != Self.unitSystem(of: configuration).rawValue
    }

    private static func unitSystem(of configuration: CoreConfiguration) -> CoreUnitSystem {
        configuration.isMetric ? .metric : .usCustomary
    }

    private func load() async {
        switch await host.systemPages(.coreConfig) {
        case let .success(value):
            let configuration = CoreConfiguration(value: value)
            state = .loaded(configuration)
            name = configuration.locationName ?? ""
            // As the frontend: a server without a time zone is shown on GMT.
            timeZone = configuration.timeZone.flatMap { $0.isEmpty ? nil : $0 } ?? "Etc/GMT"
            elevation = configuration.elevation
                .map { $0.formatted(.number.grouping(.never).locale(Self.posix)) } ?? ""
            unitSystem = Self.unitSystem(of: configuration).rawValue
            currency = configuration.currency
            country = configuration.country
            language = configuration.language
            updateUnits = true
        case let .failure(failure):
            if state.value == nil {
                state = .failed(failure.message)
            }
        }
    }

    private static var posix: Locale {
        Locale(identifier: "en_US_POSIX")
    }

    /// `config/core/update` with the home's name alone.
    private func saveName() async {
        guard nameButton != .inProgress else {
            return
        }
        nameButton = .inProgress
        error = nil
        switch await host.systemPages(.updateCoreConfig(CoreConfigUpdate(locationName: name))) {
        case .success:
            nameButton = .success
        case let .failure(failure):
            nameButton = .failure
            error = failure.message ?? panelStrings.errorLabel
        }
        // The button says how it went for a moment, as the frontend's does.
        try? await Task.sleep(for: .seconds(2))
        nameButton = .idle
    }

    /// `config/core/update` with the regional settings, as the frontend's card sends them: all of
    /// them, and whether the sensors' units follow a changed unit system.
    private func saveRegion(_ configuration: CoreConfiguration) async {
        guard regionButton != .inProgress else {
            return
        }
        regionButton = .inProgress
        error = nil
        let changed = unitSystemChanged(from: configuration)
        let update = CoreConfigUpdate(
            elevation: Double(elevation.replacingOccurrences(of: ",", with: ".")),
            unitSystem: unitSystem.flatMap(CoreUnitSystem.init(rawValue:)),
            timeZone: timeZone,
            currency: currency,
            country: country,
            language: language,
            updateUnits: updateUnits && changed
        )
        switch await host.systemPages(.updateCoreConfig(update)) {
        case .success:
            regionButton = .success
            // What the server now says, so the unit system is no longer a change.
            if case let .success(value) = await host.systemPages(.coreConfig) {
                state = .loaded(CoreConfiguration(value: value))
            }
        case let .failure(failure):
            regionButton = .failure
            error = failure.message ?? panelStrings.errorLabel
        }
        try? await Task.sleep(for: .seconds(2))
        regionButton = .idle
    }
}

#Preview {
    NavigationStack {
        DashboardSystemGeneralPage(host: DashboardSystemPagesPreviewHost())
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
