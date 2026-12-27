import HADashboardPanelsKit
import SwiftUI

/// The devices provisioned for SmartStart (`zwave_js-provisioned`), which the frontend draws as a
/// table: here a list, each entry with the device's name once it is included, its key, its
/// security classes, and whether it is included and active. An entry's button takes it off the
/// list after asking, in the words the frontend asks with (an included device stays in the
/// network).
struct ZWaveJSProvisionedPage<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardIntegrationsStrings) private var integrationsStrings
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @ObservedObject private var host: Host
    private let entryId: String
    @State private var state = DashboardSystemLoadState<[ZWaveJSProvisioningEntry]>.loading
    @State private var search = ""
    @State private var confirmation: IntegrationConfirmation?
    @State private var error: String?

    init(host: Host, entryId: String) {
        self.host = host
        self.entryId = entryId
    }

    private var strings: DashboardZWaveJSStrings {
        integrationsStrings.zwaveJS
    }

    var body: some View {
        Group {
            switch state {
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case .failed:
                DashboardSystemLoadingView(failure: .some(strings.provisionedLoadFailed))
            case let .loaded(entries):
                let shown = entries.filter {
                    search.isEmpty || $0.dsk.contains(search) || name(of: $0).localizedCaseInsensitiveContains(search)
                }
                IntegrationPageScroll {
                    ForEach(shown) { entry in
                        HAGroupedList(header: name(of: entry)) {
                            HAListItemValue(label: strings.provisionedDsk, value: entry.dsk)
                            HAListItemValue(
                                label: strings.provisionedSecurityClasses,
                                value: entry.securityClasses.map(strings.securityClass).joined(separator: ", ")
                            )
                            HAListItemValue(label: strings.provisionedIncluded) {
                                mark(entry.nodeId != nil)
                            }
                            HAListItemValue(label: strings.provisionedActive) {
                                mark(entry.status == .active)
                            }
                            HAListItemButton(
                                headline: strings.provisionedUnprovision,
                                icon: .deleteIcon,
                                endIcon: nil
                            ) {
                                ask(entry)
                            }
                        }
                    }
                }
                .searchable(text: $search, prompt: integrationsStrings.search)
                .refreshable {
                    await load()
                }
            }
        }
        .navigationTitle(strings.provisionedCaption)
        .navigationBarTitleDisplayMode(.inline)
        .integrationConfirmation($confirmation)
        .integrationError($error)
        .task {
            await load()
        }
    }

    @ViewBuilder
    private func mark(_ isSet: Bool) -> some View {
        if isSet {
            MaterialDesignIconsImage(icon: .checkIcon, size: 20)
        } else {
            Text("—")
        }
    }

    /// The device's name once the registry has it, a dash until then.
    private func name(of entry: ZWaveJSProvisioningEntry) -> String {
        entry.deviceId.flatMap { host.context.hass.devices[$0]?.displayName } ?? "—"
    }

    private func ask(_ entry: ZWaveJSProvisioningEntry) {
        confirmation = IntegrationConfirmation(
            title: strings.provisionedConfirmUnprovisionTitle,
            text: entry.nodeId != nil
                ? strings.provisionedConfirmUnprovisionTextIncluded
                : strings.provisionedConfirmUnprovisionText,
            confirm: strings.provisionedUnprovision
        ) {
            let request = ZWaveJSServerRequest.unprovisionSmartStartNode(entryId: entryId, dsk: entry.dsk, nodeId: nil)
            if case let .failure(failure) = await host.integrations(.zwaveJS(request)) {
                error = failure.message ?? panelStrings.errorLabel
            }
            await load()
        }
    }

    private func load() async {
        switch await host.integrations(.zwaveJS(.provisioningEntries(entryId: entryId))) {
        case let .success(value):
            state = .loaded(ZWaveJSProvisioningEntry.list(from: value))
        case let .failure(failure):
            if state.value == nil {
                state = .failed(failure.message)
            }
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        ZWaveJSProvisionedPage(host: host, entryId: DashboardZWaveJSPreviewFixtures.entryId)
    }
    .environmentObject(host.context)
}
