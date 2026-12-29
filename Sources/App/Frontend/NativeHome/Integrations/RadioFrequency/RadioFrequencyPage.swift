import HADashboardPanelsKit
import Shared
import SwiftUI

/// The radio frequency panel's pages (`radio-frequency-config-dashboard`,
/// `radio-frequency-devices-page`): the first says whether any transmitter or receiver is online,
/// how many are, and leads to their list; the list, which the frontend draws as a table, gives
/// each entity's name, what it does (in the server's own words), the frequencies it supports and
/// when it was last used.
struct RadioFrequencyPage<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardIntegrationsStrings) private var integrationsStrings
    @Environment(\.dashboardPanelNow) private var now
    @Environment(\.locale) private var locale
    @ObservedObject private var host: Host
    private let showsDevices: Bool
    @State private var state = DashboardSystemLoadState<[RadioFrequencyDevice]>.loading
    @State private var search = ""

    /// - Parameter showsDevices: the list of devices, rather than the dashboard.
    init(host: Host, showsDevices: Bool = false) {
        self.host = host
        self.showsDevices = showsDevices
    }

    var body: some View {
        Group {
            switch state {
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(
                    [FrontendStrings.uiPanelConfigRadioFrequencyLoadingError, message].compactMap { $0 }
                        .joined(separator: "\n")
                ))
            case let .loaded(devices):
                if showsDevices {
                    list(devices)
                } else {
                    dashboard(devices)
                }
            }
        }
        .navigationTitle(
            showsDevices ? FrontendStrings.uiPanelConfigRadioFrequencyDevicesNavigation : FrontendStrings
                .uiPanelConfigRadioFrequencyTitle
        )
        .navigationBarTitleDisplayMode(showsDevices ? .inline : .large)
        .task {
            switch await host.integrations(.radioFrequency(.list)) {
            case let .success(value):
                state = .loaded(RadioFrequencyDevice.list(from: value))
            case let .failure(failure):
                state = .failed(failure.message)
            }
        }
    }

    private func dashboard(_ devices: [RadioFrequencyDevice]) -> some View {
        let states = host.context.hass.states
        let online = devices.filter { states[$0.entityId].map { $0.state != "unavailable" } ?? false }.count
        return IntegrationPageScroll {
            HAGroupedList {
                IntegrationStatusRow(
                    level: online == 0 ? .offline : .online,
                    status: online == 0 ? FrontendStrings.uiPanelConfigRadioFrequencyStatusOffline : FrontendStrings
                        .uiPanelConfigRadioFrequencyStatusOnline,
                    detail: FrontendStrings.format(
                        FrontendStrings.uiPanelConfigRadioFrequencyDevicesOnlineSummary,
                        ["online": String(online), "total": String(devices.count)]
                    )
                )
            }
            HAGroupedList {
                IntegrationLinkRow(
                    path: RadioFrequencyRoute.devices.address,
                    headline: FrontendStrings.format(
                        FrontendStrings.uiPanelConfigRadioFrequencyDevicesCount,
                        ["count": devices.count]
                    ),
                    icon: .devicesIcon,
                    onUnavailable: {
                        host.presentUnavailable(FrontendStrings.uiPanelConfigRadioFrequencyDevicesNavigation)
                    }
                )
            }
        }
    }

    private func list(_ devices: [RadioFrequencyDevice]) -> some View {
        let shown = devices.filter { search.isEmpty || name(of: $0).localizedCaseInsensitiveContains(search) }
        return IntegrationPageScroll {
            if shown.isEmpty {
                HAGroupedList {
                    HAGroupedListNote(FrontendStrings.uiPanelConfigRadioFrequencyNoDevices)
                }
            }
            ForEach(shown) { device in
                HAGroupedList(header: name(of: device)) {
                    HAListItemValue(
                        label: FrontendStrings.uiPanelConfigRadioFrequencyType,
                        value: typeLabel(device.type)
                    )
                    HAListItemValue(
                        label: FrontendStrings.uiPanelConfigRadioFrequencyFrequencies,
                        value: device.frequencyRanges.isEmpty ? "—" : device.formattedFrequencies(locale: locale)
                    )
                    HAListItemValue(label: FrontendStrings.uiPanelConfigRadioFrequencyLastUsed, value: lastUsed(device))
                }
            }
        }
        .searchable(text: $search, prompt: integrationsStrings.search)
    }

    private func name(of device: RadioFrequencyDevice) -> String {
        let hass = host.context.hass
        return hass.states[device.entityId]?.attributes["friendly_name"]?.stringValue
            ?? hass.entities[device.entityId]?.name ?? device.entityId
    }

    /// `component.radio_frequency.entity_component.<type>.name`, as the server translates it.
    private func typeLabel(_ type: RadioFrequencyDeviceType) -> String {
        host.context.presenter.wording.translations["component.radio_frequency.entity_component.\(type.rawValue).name"]
            ?? type.rawValue.capitalized
    }

    /// The entity's state holds when it was last used.
    private func lastUsed(_ device: RadioFrequencyDevice) -> String {
        guard let date = InfraredDevice.lastUsed(host.context.hass.states[device.entityId]?.state) else {
            return "—"
        }
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = locale
        return formatter.localizedString(for: date, relativeTo: now ?? Date())
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        RadioFrequencyPage(host: host, showsDevices: true)
    }
    .environmentObject(host.context)
}
