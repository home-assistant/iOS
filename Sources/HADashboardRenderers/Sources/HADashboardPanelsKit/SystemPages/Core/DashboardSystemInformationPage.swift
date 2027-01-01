import HADashboardUIKit
import SwiftUI

/// The system information (`dialog-system-information`), in a sheet's stack: what the Supervisor
/// finds unhealthy or unsupported, how much processor and memory Core and the Supervisor use,
/// and what each integration says of its health, each check as it ends, with the bar's button
/// that copies it all as the frontend's report for GitHub.
public struct DashboardSystemInformationPage<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Environment(\.locale) private var locale
    @Environment(\.openURL) private var openURL
    @ObservedObject private var host: Host
    @State private var info: SystemHealthInfo?
    @State private var resolution = SupervisorResolution()
    @State private var coreStats: HADashboardValue?
    @State private var supervisorStats: HADashboardValue?
    @State private var names: [String: String] = [:]
    @State private var hasCopied = false
    /// The server's version, which the documentation's addresses carry.
    @State private var version: String?

    public init(host: Host) {
        self.host = host
    }

    private var strings: SystemPagesCoreStrings {
        pagesStrings.core
    }

    public var body: some View {
        Group {
            if let info {
                list(info)
            } else {
                DashboardSystemLoadingView(failure: nil)
            }
        }
        .navigationTitle(strings.systemInformation)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                CloseButton()
            }
            ToolbarItem(placement: .primaryAction) {
                Button {
                    copy()
                } label: {
                    Label(
                        hasCopied ? strings.copiedToClipboard : strings.healthCopy,
                        systemSymbol: hasCopied ? .checkmark : .docOnDoc
                    )
                }
                .disabled(info == nil)
            }
        }
        .task {
            await load()
        }
        .task(id: hasCopied) {
            guard hasCopied else {
                return
            }
            try? await Task.sleep(for: .seconds(3))
            hasCopied = false
        }
    }

    private func list(_ info: SystemHealthInfo) -> some View {
        HAInsetList {
            if !resolution.unhealthy.isEmpty {
                notice(strings.unhealthyTitle, reasons: resolution.unhealthy, isUnhealthy: true)
            }
            if !resolution.unsupported.isEmpty {
                notice(strings.unsupportedTitle, reasons: resolution.unsupported, isUnhealthy: false)
            }
            if let coreStats {
                stats(strings.coreStats, coreStats)
            }
            if let supervisorStats {
                stats(strings.supervisorStats, supervisorStats)
            }
            ForEach(info.sortedDomains, id: \.self) { domain in
                Section {
                    ForEach(info.sortedKeys(of: domain), id: \.self) { key in
                        check(
                            names["component.\(domain).system_health.info.\(key)"] ?? key,
                            info.domains[domain]?.info[key]
                        )
                    }
                    if let manage = info.domains[domain]?.manageURL {
                        Button(strings.healthManage) {
                            host.context.perform(.navigate(path: manage))
                        }
                    }
                } header: {
                    if domain != SystemHealthInfo.homeAssistant {
                        Text(host.context.presenter.integrationName(domain))
                    }
                }
            }
        }
    }

    private func notice(_ title: String, reasons: [String], isUnhealthy: Bool) -> some View {
        Section {
            HAAlertView(title: title, alertType: isUnhealthy ? .error : .warning) {
                Text(reasons.joined(separator: ", "))
            }
            .listRowInsets(EdgeInsets())
            ForEach(reasons, id: \.self) { reason in
                let address = SupervisorResolution.documentationURL(
                    reason: reason,
                    isUnhealthy: isUnhealthy,
                    version: version
                )
                if let url = URL(string: address) {
                    Link("\(strings.learnMore): \(reason)", destination: url)
                }
            }
        }
    }

    private func stats(_ title: String, _ value: HADashboardValue) -> some View {
        Section(title) {
            LabeledContent(strings.cpuUsage, value: percent(value["cpu_percent"]?.doubleValue))
            LabeledContent(strings.ramUsage, value: percent(value["memory_percent"]?.doubleValue))
        }
    }

    private func percent(_ value: Double?) -> String {
        value.map { "\($0.formatted(.number.precision(.fractionLength(0 ... 1)).locale(locale))) %" } ?? "—"
    }

    @ViewBuilder
    private func check(_ name: String, _ value: SystemHealthValue?) -> some View {
        switch value {
        case let .text(text):
            LabeledContent(name, value: text)
        case let .date(date):
            LabeledContent(name, value: format(date))
        case .pending:
            LabeledContent(name) {
                ProgressView()
            }
        case let .failed(error, moreInfo):
            LabeledContent(name) {
                VStack(alignment: .trailing, spacing: 2) {
                    Text(error)
                        .foregroundStyle(Color.haErrorColor)
                    if let url = moreInfo.flatMap(URL.init(string:)) {
                        Link(strings.healthMoreInfo, destination: url)
                            .haFont(.footnote)
                    }
                }
            }
        case nil:
            LabeledContent(name, value: "")
        }
    }

    private func format(_ date: Date) -> String {
        host.context.presenter.dateTimeText(date)
    }

    /// `_copyInfo`: the report for GitHub, on the pasteboard.
    private func copy() {
        guard let info else {
            return
        }
        UIPasteboard.general.string = info.report(
            integrationName: host.context.presenter.integrationName,
            formatDate: format
        )
        hasCopied = true
    }

    private func load() async {
        let language = locale.language.languageCode?.identifier ?? "en"
        if case let .success(value) = await host.systemPages(.systemHealthTranslations(language: language)) {
            names = (value["resources"]?.objectValue ?? [:]).compactMapValues(\.stringValue)
        }
        if case let .success(value) = await host.systemPages(.coreConfig) {
            version = value["version"]?.stringValue
        }
        if await SystemPagesComponents.hasSupervisor(host) {
            if case let .success(value) = await host.systemPages(.supervisorResolution) {
                resolution = SupervisorResolution(value: value)
            }
            coreStats = try? await host.systemPages(.supervisorContainerStats(container: "core")).get()
            supervisorStats = try? await host.systemPages(.supervisorContainerStats(container: "supervisor")).get()
        }
        var building = SystemHealthInfo()
        for await event in host.systemPagesEvents(.systemHealth) {
            let finished = building.apply(event)
            info = building
            if finished {
                break
            }
        }
        // A server that says nothing of its health still gets an (empty) page, not a spinner.
        info = building
    }
}

#Preview {
    NavigationStack {
        DashboardSystemInformationPage(host: DashboardSystemPagesPreviewHost())
    }
}
