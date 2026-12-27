import HADashboardPanelsKit
import SwiftUI

/// The driver's log of a Z-Wave network (`zwave_js-logs`): the level it logs at, which can be
/// changed, and the lines it writes while the page is shown, followed over their subscription.
/// The bar's button hands the lines to the system's share sheet as `zwave_js.log`, as the
/// frontend downloads them.
struct ZWaveJSLogsPage<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardIntegrationsStrings) private var integrationsStrings
    @ObservedObject private var host: Host
    private let entryId: String
    @State private var level: ZWaveJSLogLevel?
    @State private var lines: [String] = []
    @State private var share: DashboardShareItem?

    init(host: Host, entryId: String) {
        self.host = host
        self.entryId = entryId
    }

    private var strings: DashboardZWaveJSStrings {
        integrationsStrings.zwaveJS
    }

    var body: some View {
        IntegrationPageScroll {
            IntegrationSectionHeader(strings.logsTitle)
            if let level {
                HASelect(
                    label: strings.logsLogLevel,
                    options: ZWaveJSLogLevel.allCases.map { HASelectOption(id: $0, title: $0.rawValue.capitalized) },
                    selection: Binding(get: { level }, set: { change(to: $0) })
                )
            }
            HACodeText(lines.joined(separator: "\n"))
        }
        .navigationTitle(strings.logsCaption)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    download()
                } label: {
                    Label(strings.logsDownloadLogs, systemSymbol: .squareAndArrowDown)
                }
                .disabled(lines.isEmpty)
            }
        }
        .dashboardShareSheet(item: $share)
        .task(id: entryId) {
            if case let .success(value) = await host.integrations(.zwaveJS(.logConfig(entryId: entryId))) {
                level = ZWaveJSLogConfig(value: value).level.flatMap(ZWaveJSLogLevel.init(rawValue:))
            }
        }
        .task(id: entryId) {
            lines.append(strings.logsSubscribedToLogs)
            for await message in host.integrationsEvents(.zwaveJS(.logUpdates(entryId: entryId))) {
                switch ZWaveJSLogUpdate(value: message) {
                case let .lines(new): lines.append(contentsOf: new)
                case let .config(config): level = config.level.flatMap(ZWaveJSLogLevel.init(rawValue:)) ?? level
                case nil: break
                }
            }
        }
    }

    /// As the frontend: nothing is sent when the level is the one already set, and the change is
    /// written in the log.
    private func change(to new: ZWaveJSLogLevel) {
        guard new != level else {
            return
        }
        level = new
        lines.append(strings.logsLogLevelChanged(new.rawValue.capitalized))
        Task {
            _ = await host.integrations(.zwaveJS(.setLogLevel(entryId: entryId, level: new)))
        }
    }

    private func download() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("zwave_js.log")
        if (try? lines.joined(separator: "\n").write(to: url, atomically: true, encoding: .utf8)) != nil {
            share = DashboardShareItem(items: [url])
        }
    }
}

#Preview {
    NavigationStack {
        ZWaveJSLogsPage(
            host: DashboardIntegrationsPreviewFixtures.host(),
            entryId: DashboardZWaveJSPreviewFixtures.entryId
        )
    }
}
