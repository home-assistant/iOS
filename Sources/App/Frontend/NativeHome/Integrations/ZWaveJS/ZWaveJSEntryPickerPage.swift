import HADashboardPanelsKit
import SwiftUI

/// The page that chooses among the Z-Wave networks (`zwave_js-config-entry-picker`): the
/// integration's entries that are neither disabled nor ignored, by name. With one network the
/// frontend goes straight to its dashboard, and so does this page: it draws that dashboard in its
/// own place.
struct ZWaveJSEntryPickerPage<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardIntegrationsStrings) private var integrationsStrings
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<[ConfigEntry]>.loading

    init(host: Host) {
        self.host = host
    }

    private var strings: DashboardZWaveJSStrings {
        integrationsStrings.zwaveJS
    }

    var body: some View {
        switch state {
        case .loading:
            DashboardSystemLoadingView(failure: nil)
                .navigationTitle("Z-Wave")
                .navigationBarTitleDisplayMode(.inline)
                .task {
                    await load()
                }
        case let .failed(message):
            DashboardSystemLoadingView(failure: .some(message))
                .navigationTitle("Z-Wave")
        case let .loaded(entries):
            if entries.count == 1, let entry = entries.first {
                ZWaveJSDashboardPage(host: host, entryId: entry.entryId)
            } else {
                IntegrationPageScroll {
                    HAGroupedList(header: strings.pickerTitle) {
                        if entries.isEmpty {
                            HAGroupedListNote(strings.pickerNoEntries)
                        }
                        ForEach(entries) { entry in
                            IntegrationLinkRow(
                                path: ZWaveJSRoute.dashboard(configEntry: entry.entryId).address,
                                headline: entry.title,
                                onUnavailable: { host.presentUnavailable(entry.title) }
                            )
                        }
                    }
                }
                .navigationTitle("Z-Wave")
                .navigationBarTitleDisplayMode(.inline)
            }
        }
    }

    private func load() async {
        switch await host.integrations(.common(.configEntries(domain: "zwave_js"))) {
        case let .success(value):
            state = .loaded(
                ConfigEntry.list(from: value).filter { !$0.isDisabled && !$0.isIgnored }
                    .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
            )
        case let .failure(failure):
            state = .failed(failure.message)
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        ZWaveJSEntryPickerPage(host: host)
    }
    .integrationsDestination(host: host)
    .environmentObject(host.context)
}
