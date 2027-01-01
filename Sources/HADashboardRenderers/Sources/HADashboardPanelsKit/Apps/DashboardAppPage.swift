import HADashboardUIKit
import SFSafeSymbols
import SwiftUI

/// An installed app's page (`ha-config-app-dashboard` with `supervisor-app-info`): what it is, its
/// controls and settings, what it uses while it runs, and the ways to its documentation,
/// configuration and log.
///
/// The frontend's tabs are rows that lead to the other pages; the controls' menu is in the bar.
public struct DashboardAppPage<Host: DashboardAppsHost>: View {
    @Environment(\.dashboardAppsStrings) private var strings
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dismiss) private var dismiss
    @StateObject private var model: DashboardAppModel<Host>
    @ObservedObject private var host: Host
    private let isFromStore: Bool
    @State private var logoURL: URL?
    @State private var changelog: String?
    @State private var isAskingToUninstall = false
    @State private var pushed: String?
    @State private var unavailableName = ""

    public init(host: Host, slug: String, isFromStore: Bool = false, repositoryURL: String? = nil) {
        self.host = host
        self.isFromStore = isFromStore
        _model = StateObject(wrappedValue: DashboardAppModel(host: host, slug: slug, repositoryURL: repositoryURL))
    }

    public var body: some View {
        Group {
            switch model.app {
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            case let .loaded(app):
                content(app)
            }
        }
        .navigationTitle(model.app.value?.displayName ?? "")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if let app = model.app.value, app.isInstalled {
                ToolbarItem(placement: .primaryAction) {
                    menu(app)
                }
            }
        }
        .appNotice($model.notice) {
            push("/config/logs?provider=supervisor", name: strings.supervisorLogs)
        }
        .alert(
            strings.dashboardActionErrorStartInvalidConfig,
            isPresented: Binding(get: { model.invalidOptions != nil }, set: {
                if !$0 {
                    model.invalidOptions = nil
                }
            }),
            presenting: model.invalidOptions
        ) { _ in
            Button(strings.dashboardActionErrorGoToConfig) {
                push(tab: .configuration, name: strings.panelConfiguration)
            }
            Button(panelStrings.cancelLabel, role: .cancel) {}
        } message: { summary in
            Text(summary)
        }
        .sheet(isPresented: $isAskingToUninstall) {
            AppUninstallSheet(name: model.app.value?.displayName ?? "") { removesConfiguration in
                Task {
                    await model.uninstall(removesConfiguration: removesConfiguration, strings: strings)
                }
            }
            .modifier(host.surroundings())
        }
        .sheet(isPresented: Binding(get: { changelog != nil }, set: {
            if !$0 {
                changelog = nil
            }
        })) {
            AppChangelogSheet(changelog: changelog ?? "")
                .modifier(host.surroundings())
        }
        .alert(
            strings.myAddRepositoryTitle,
            isPresented: Binding(get: { model.missingRepository != nil }, set: { _ in }),
            presenting: model.missingRepository
        ) { url in
            Button(strings.repositoriesAdd) {
                Task {
                    await model.addMissingRepository(url)
                }
            }
            Button(panelStrings.cancelLabel, role: .cancel) {
                model.declineMissingRepository(strings: strings)
            }
        } message: { url in
            Text(strings.myAddRepositoryDescription(url))
        }
        .integrationPush($pushed) { _ in
            host.presentUnavailable(unavailableName)
        }
        .onChange(of: model.isGone) { isGone in
            // The app is gone: back to the list, as the frontend goes.
            if isGone {
                dismiss()
            }
        }
        .task {
            async let loading: Void = model.load()
            await model.listen()
            await loading
        }
    }

    // MARK: The page

    private func content(_ app: SupervisorApp) -> some View {
        IntegrationPageScroll {
            if app.isProtected == false {
                HAAlertView(title: strings.dashboardProtectionModeTitle, alertType: .error, narrow: true) {
                    Text(strings.dashboardProtectionModeContent)
                } action: {
                    Button(strings.dashboardProtectionModeEnable) {
                        Task {
                            await model.setProtected(true, strings: strings)
                        }
                    }
                    .buttonStyle(.haCompact(.danger, appearance: .plain))
                    .disabled(model.isLocked)
                }
            }
            infoCard(app)
            if app.isInstalled {
                controlsCard(app)
            }
            if app.isInstalled || app.hasDocumentation {
                tabs(app)
            }
            if let longDescription = app.longDescription {
                HACard {
                    HAMarkdownText(longDescription)
                        .padding(DesignSystem.Spaces.two)
                }
            }
        }
        .refreshable {
            await model.load()
        }
        .task(id: app.slug) {
            logoURL = app.hasLogo ? await host.serverURL(app.logoPath) : nil
        }
    }

    private func menu(_ app: SupervisorApp) -> some View {
        Menu {
            Button(role: .destructive) {
                isAskingToUninstall = true
            } label: {
                Label(strings.dashboardUninstall, systemSymbol: .trash)
            }
            .disabled(model.isLocked)
            if app.isBuiltLocally {
                Button(role: .destructive) {
                    Task {
                        await model.rebuild(strings: strings)
                    }
                } label: {
                    Label(strings.dashboardRebuild, systemSymbol: .hammer)
                }
            }
        } label: {
            Label(strings.menu, systemSymbol: .ellipsis)
        }
    }

    // MARK: What the app is

    private func infoCard(_ app: SupervisorApp) -> some View {
        HACard {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                if app.hasLogo, let logoURL {
                    AsyncImage(url: logoURL) { image in
                        image
                            .resizable()
                            .scaledToFit()
                    } placeholder: {
                        Color.clear
                    }
                    .frame(maxWidth: .infinity, maxHeight: 60, alignment: .leading)
                    .accessibilityHidden(true)
                }
                version(app)
                HStack(spacing: DesignSystem.Spaces.one) {
                    if app.isInstalled {
                        AppStateLabel(state: app.state)
                    }
                    Spacer(minLength: DesignSystem.Spaces.one)
                    if app.isUpdateAvailable || isUpdating {
                        AppTagLabel(
                            label: isUpdating ? strings.stateUpdating : strings.stateUpdateAvailable,
                            icon: .arrowUpBoldCircleOutlineIcon,
                            variant: .brand
                        )
                    }
                }
                AppCapabilityChips(app: app) {
                    model.notice = $0
                }
                if let error = model.error {
                    HAAlertView(alertType: .error, narrow: true) {
                        Text(error)
                    } action: {
                        Button(strings.supervisorLogs) {
                            push("/config/logs?provider=supervisor", name: strings.supervisorLogs)
                        }
                        .buttonStyle(.haCompact(appearance: .plain))
                    }
                }
                Text(app.summary)
                    .haFont(.system(size: 16))
                    .fixedSize(horizontal: false, vertical: true)
                visit(app)
                infoActions(app)
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// Whether the app's update entity says an update runs (`in_progress`).
    private var isUpdating: Bool {
        guard let entityId = model.updateEntityId else {
            return false
        }
        return host.context.states.entity(entityId)?.attributes["in_progress"] as? Bool == true
    }

    @ViewBuilder
    private func version(_ app: SupervisorApp) -> some View {
        HStack(spacing: DesignSystem.Spaces.half) {
            if let version = app.version {
                Text(strings.dashboardCurrentVersion(version))
            } else if let latestVersion = app.latestVersion {
                Text(latestVersion)
            }
            if app.hasChangelog {
                Button("(\(strings.dashboardChangelog))") {
                    Task {
                        changelog = await model.changelog(strings: strings)
                    }
                }
                .buttonStyle(.plain)
                .foregroundStyle(Color.haPrimary)
            }
        }
        .haFont(.system(size: 14))
        .foregroundStyle(.secondary)
    }

    /// "Visit <name> page for more details.", the name leading to the app's own site.
    @ViewBuilder
    private func visit(_ app: SupervisorApp) -> some View {
        let name = app.displayName
        if let url = app.url, let scheme = URL(string: url)?.scheme?.lowercased(),
           scheme == "http" || scheme == "https",
           let text = try? AttributedString(markdown: strings.dashboardVisitAppPage("[\(name)](\(url))")) {
            Text(text)
                .haFont(.system(size: 14))
                .tint(Color.haPrimary)
        } else {
            Text(strings.dashboardVisitAppPage(name))
                .haFont(.system(size: 14))
        }
    }

    @ViewBuilder
    private func infoActions(_ app: SupervisorApp) -> some View {
        let offersUpdate = app.isUpdateAvailable && model.updateEntityId != nil
        if offersUpdate || app.showsWebUI || app.showsIngressUI || !app.isInstalled {
            HStack(spacing: DesignSystem.Spaces.one) {
                if !app.isInstalled {
                    IntegrationProgressButton(
                        strings.dashboardInstall,
                        icon: .downloadIcon,
                        state: model.running == .install ? .inProgress : .idle
                    ) {
                        Task {
                            await model.install(strings: strings)
                        }
                    }
                    .disabled(!app.isAvailable)
                }
                if offersUpdate, let entityId = model.updateEntityId {
                    // The update is the entity's to do, with its choice of a backup first.
                    IntegrationProgressButton(strings.update, icon: .arrowUpBoldCircleOutlineIcon) {
                        host.context.perform(.moreInfo(entityId: entityId))
                    }
                }
                if app.showsWebUI || app.showsIngressUI {
                    Button(strings.dashboardOpenWebUi) {
                        Task {
                            await model.openInterface()
                        }
                    }
                    .buttonStyle(.haCompact(appearance: .plain))
                }
            }
        }
    }

    // MARK: The controls

    private func controlsCard(_ app: SupervisorApp) -> some View {
        HAGroupedList(header: strings.dashboardControls) {
            if app.isSystemManaged {
                HAAlertView(title: strings.dashboardSystemManagedTitle, alertType: .warning, narrow: true) {
                    Text(strings.dashboardSystemManagedDescription)
                } action: {
                    if !model.isControlEnabled {
                        Button(strings.dashboardSystemManagedTakeControl) {
                            model.isControlEnabled = true
                        }
                        .buttonStyle(.haCompact(appearance: .plain))
                    }
                }
                .padding(DesignSystem.Spaces.one)
                .haThemedText()
                .background(Color.haCardBackground)
            }
            if model.isUninstalling {
                HAAlertView(title: strings.dashboardUninstalling, alertType: .error) {
                    ProgressView()
                        .controlSize(.small)
                }
                .padding(DesignSystem.Spaces.one)
                .haThemedText()
                .background(Color.haCardBackground)
            }
            actions(app)
            switches(app)
            if app.isRunning {
                usage(app)
            }
        }
    }

    private func actions(_ app: SupervisorApp) -> some View {
        HStack(spacing: DesignSystem.Spaces.one) {
            if app.isRunning {
                IntegrationProgressButton(
                    strings.dashboardStop,
                    icon: .stopIcon,
                    state: model.running == .stop ? .inProgress : .idle,
                    isPlain: true
                ) {
                    Task {
                        await model.stop(strings: strings)
                    }
                }
                .disabled(model.isLocked)
                IntegrationProgressButton(
                    strings.dashboardRestart,
                    icon: .restartIcon,
                    state: model.running == .restart ? .inProgress : .idle
                ) {
                    Task {
                        await model.restart(strings: strings)
                    }
                }
                .disabled(model.isLocked)
            } else {
                IntegrationProgressButton(
                    strings.dashboardStart,
                    icon: .playIcon,
                    state: model.running == .start || app.state == .startup ? .inProgress : .idle
                ) {
                    Task {
                        await model.start(strings: strings)
                    }
                }
            }
            Spacer(minLength: .zero)
        }
        .padding(DesignSystem.Spaces.oneAndHalf)
        .frame(maxWidth: .infinity, alignment: .leading)
        .haThemedText()
        .background(Color.haCardBackground)
    }

    @ViewBuilder
    private func switches(_ app: SupervisorApp) -> some View {
        option(
            strings.dashboardOptionBootTitle,
            strings.dashboardOptionBootDescription,
            isOn: app.boot == .auto
        ) {
            .setOption(slug: app.slug, .boot($0 ? .auto : .manual))
        }
        if app.startup != .once {
            option(
                strings.dashboardOptionWatchdogTitle,
                strings.dashboardOptionWatchdogDescription,
                isOn: app.hasWatchdog
            ) {
                .setOption(slug: app.slug, .watchdog($0))
            }
        }
        option(
            strings.dashboardOptionAutoUpdateTitle,
            strings.dashboardOptionAutoUpdateDescription,
            isOn: app.isAutoUpdated
        ) {
            .setOption(slug: app.slug, .autoUpdate($0))
        }
        if app.hasIngress {
            option(
                strings.dashboardOptionIngressPanelTitle,
                strings.dashboardOptionIngressPanelDescription,
                isOn: app.showsInSidebar
            ) {
                .setOption(slug: app.slug, .ingressPanel($0))
            }
        }
        if app.usesProtectedOptions {
            option(
                strings.dashboardOptionProtectedTitle,
                strings.dashboardOptionProtectedDescription,
                isOn: app.isProtected ?? false
            ) {
                .setProtected(slug: app.slug, $0)
            }
        }
    }

    /// A switch of the controls: it shows what the server says, and asks the server to change it.
    private func option(
        _ title: String,
        _ description: String,
        isOn: Bool,
        request: @escaping (Bool) -> AppsServerRequest
    ) -> some View {
        IntegrationSwitchRow(headline: title, supportingText: description, isOn: Binding(get: { isOn }, set: { value in
            Task {
                switch request(value) {
                case let .setOption(_, change): await model.set(change, strings: strings)
                case let .setProtected(_, isProtected): await model.setProtected(isProtected, strings: strings)
                default: break
                }
            }
        }))
        .disabled(model.isLocked)
    }

    @ViewBuilder
    private func usage(_ app: SupervisorApp) -> some View {
        HAListItemValue(label: strings.dashboardHostname) {
            Text(app.hostname ?? "")
                .haFont(.system(size: 14, design: .monospaced))
                .textSelection(.enabled)
        }
        VStack(spacing: DesignSystem.Spaces.one) {
            HAMetric(heading: strings.dashboardCpuUsage, value: model.stats?.cpuPercent ?? 0)
            HAMetric(heading: strings.dashboardRamUsage, value: model.stats?.memoryPercent ?? 0)
        }
        .padding(DesignSystem.Spaces.oneAndHalf)
        .haThemedText()
        .background(Color.haCardBackground)
    }

    // MARK: The other tabs

    private func tabs(_ app: SupervisorApp) -> some View {
        HAGroupedList {
            if app.hasDocumentation {
                tab(.documentation, strings.panelDocumentation, icon: .fileDocumentIcon)
            }
            if app.isInstalled {
                tab(.configuration, strings.panelConfiguration, icon: .cogsIcon)
                HAListItemButton(headline: strings.panelLog, icon: .textBoxOutlineIcon) {
                    push(AppsRoute.logsAddress(slug: model.slug), name: strings.panelLog)
                }
            }
        }
    }

    private func tab(_ tab: AppTab, _ name: String, icon: MaterialDesignIcons) -> some View {
        HAListItemButton(headline: name, icon: icon) {
            push(tab: tab, name: name)
        }
    }

    private func push(tab: AppTab, name: String) {
        push(AppsRoute.app(slug: model.slug, tab: tab, isFromStore: false).address, name: name)
    }

    /// Goes to a page by its address, or has the host say that the page has no native version.
    private func push(_ path: String, name: String) {
        unavailableName = name
        pushed = path
    }
}

#Preview {
    let host = DashboardAppsPreviewFixtures.host()
    return NavigationStack {
        DashboardAppPage(host: host, slug: "core_mosquitto")
    }
    .appsDestination(host: host)
    .environmentObject(host.context)
}
