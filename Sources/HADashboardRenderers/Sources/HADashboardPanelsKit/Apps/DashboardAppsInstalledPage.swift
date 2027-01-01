import HADashboardUIKit
import SFSafeSymbols
import SwiftUI

/// The installed apps (`ha-config-apps-installed`): a card for each, searched by name, kept
/// current by the Supervisor's events, with the check for updates and the way to the store in the
/// bar.
public struct DashboardAppsInstalledPage<Host: DashboardAppsHost>: View {
    @Environment(\.dashboardAppsStrings) private var strings
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.locale) private var locale
    @ObservedObject private var host: Host
    @State private var installed: DashboardSystemLoadState<InstalledApps> = .loading
    @State private var filter = ""
    @State private var isCheckingUpdates = false
    @State private var toast: String?
    @State private var toasts = 0
    @State private var pushed: String?
    @State private var error: String?

    public init(host: Host) {
        self.host = host
    }

    public var body: some View {
        Group {
            switch installed {
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message ?? strings.errorLoading))
            case let .loaded(installed):
                if installed.apps.isEmpty {
                    emptyState
                } else {
                    list(installed)
                }
            }
        }
        .navigationTitle(strings.caption)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Button {
                    Task {
                        await checkForUpdates()
                    }
                } label: {
                    Label(strings.storeCheckUpdates, systemSymbol: .arrowClockwise)
                }
                .disabled(isCheckingUpdates)
                if installed.value?.apps.isEmpty == false {
                    Button {
                        pushed = AppsRoute.available.address
                    } label: {
                        Label(strings.installedAddApp, systemSymbol: .plus)
                    }
                }
            }
        }
        .overlay(alignment: .bottom) {
            if let toast {
                HAToast(toast)
                    .padding(DesignSystem.Spaces.two)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .task(id: toasts) {
            guard toast != nil, !isCheckingUpdates else {
                return
            }
            try? await Task.sleep(for: .seconds(3))
            if !Task.isCancelled {
                toast = nil
            }
        }
        .integrationPush($pushed) { _ in
            host.presentUnavailable(strings.storeTitle)
        }
        .integrationError($error)
        .task {
            // Events sent while the page was away are lost: the list is read after each
            // subscription, as the frontend does.
            async let loading: Void = load()
            for await value in host.appsEvents(.supervisorEvents) {
                if let event = AppEvent(value: value) {
                    await handle(event)
                }
            }
            await loading
        }
    }

    private var emptyState: some View {
        HAEmptyStateView(
            icon: .puzzleIcon,
            heading: strings.installedEmptyHeader,
            description: strings.installedEmptyText
        ) {
            Button(strings.installedAddApp) {
                pushed = AppsRoute.available.address
            }
            .buttonStyle(.haCompact(appearance: .filled))
            Button(strings.learnMore) {
                host.context.perform(.openURL("https://www.home-assistant.io/apps/"))
            }
            .buttonStyle(.haCompact(appearance: .plain))
        }
    }

    private func list(_ installed: InstalledApps) -> some View {
        let shown = installed.shown(filter: filter, locale: locale)
        return ScrollView {
            LazyVStack(spacing: DesignSystem.Spaces.two) {
                if shown.isEmpty {
                    Text(strings.installedNoResults)
                        .haFont(.system(size: 14))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, DesignSystem.Spaces.four)
                }
                ForEach(shown) { app in
                    AppCardView(host: host, app: app, operation: installed.operations[app.slug]) {
                        pushed = AppsRoute.app(slug: app.slug, tab: .info, isFromStore: false).address
                    }
                }
            }
            .padding(DesignSystem.Spaces.two)
        }
        .searchable(text: $filter, prompt: strings.installedSearch(installed.apps.count))
        .refreshable {
            await load()
        }
    }

    private func load() async {
        // Both at once; the jobs only decorate the list, so they must not fail the page.
        async let apps = host.apps(.apps)
        async let jobs = host.apps(.jobs)
        switch await apps {
        case let .success(value):
            installed = await .loaded(InstalledApps(apps: value, jobs: try? jobs.get()))
        case let .failure(failure):
            _ = await jobs
            if installed.value == nil {
                installed = .failed(failure.message)
            }
        }
    }

    private func handle(_ event: AppEvent) async {
        guard var current = installed.value else {
            return
        }
        let effect = current.apply(event)
        installed = .loaded(current)
        switch effect {
        case .none:
            break
        case .reload:
            await load()
        case let .readInstalling(slug):
            if case let .success(value) = await host.apps(.app(slug: slug)), var current = installed.value {
                current.addInstalling(SupervisorApp(value: value))
                installed = .loaded(current)
            }
        }
    }

    /// `checkForAppUpdates`: reloads the store, reads the list again, and says how many of the apps
    /// have an update.
    private func checkForUpdates() async {
        isCheckingUpdates = true
        toast = strings.storeCheckingUpdates
        defer {
            isCheckingUpdates = false
            toasts += 1
        }
        if case let .failure(failure) = await host.apps(.reloadStore) {
            toast = nil
            error = failure.message ?? panelStrings.errorLabel
            return
        }
        // A full load keeps the cards of apps that are still installing.
        await load()
        let count = installed.value?.updateCount ?? 0
        toast = count > 0 ? strings.storeUpdatesAvailable(count) : strings.storeNoUpdates
    }
}

#Preview {
    let host = DashboardAppsPreviewFixtures.host()
    return NavigationStack {
        DashboardAppsInstalledPage(host: host)
    }
    .appsDestination(host: host)
    .environmentObject(host.context)
}
