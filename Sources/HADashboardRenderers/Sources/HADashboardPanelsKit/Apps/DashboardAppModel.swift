import HADashboardUIKit
import SwiftUI

/// What an app's page shows and does (`ha-config-app-dashboard`, `supervisor-app-info`): the app's
/// info kept current by the Supervisor's events, what it uses while it runs, and each action with
/// what the frontend does before and after it.
@MainActor
final class DashboardAppModel<Host: DashboardAppsHost>: ObservableObject {
    @Published private(set) var app: DashboardSystemLoadState<SupervisorApp> = .loading
    @Published private(set) var stats: AppStats?
    /// What a switch could not save, shown over the app's description.
    @Published var error: String?
    @Published var notice: AppNotice?
    /// What is wrong with the saved options, found before a start, with the way to them.
    @Published var invalidOptions: String?
    /// The action whose button shows that it runs.
    @Published private(set) var running: AppAction?
    @Published private(set) var isUninstalling = false
    /// Whether a system-managed app's controls were taken over for this visit.
    @Published var isControlEnabled = false
    @Published private(set) var updateEntityId: String?
    /// Whether the app was uninstalled from this page, which then goes back.
    @Published private(set) var isGone = false

    let host: Host
    let slug: String
    /// The Supervisor sends an event each time a field changes, so the fields of the last events
    /// are never older than those of an answer (`_eventUpdate`).
    private var eventUpdate: [String: HADashboardValue] = [:]
    private var refreshes = 0
    /// The repository of the page's address, until it was asked about.
    private var repositoryURL: String?
    /// The repository to ask to add, the server not knowing the app nor the repository.
    @Published private(set) var missingRepository: String?

    /// - Parameter repositoryURL: The repository the app comes from, offered to be added when the
    ///   server does not know the app.
    init(host: Host, slug: String, repositoryURL: String? = nil) {
        self.host = host
        self.slug = slug
        self.repositoryURL = repositoryURL
    }

    /// Whether the controls are held back: a system-managed app's until they are taken over, and
    /// any app's while it is uninstalled.
    var isLocked: Bool {
        (app.value?.isSystemManaged == true && !isControlEnabled) || isUninstalling
    }

    private static var unknownError: String { "Unknown error, see supervisor logs" }

    // MARK: Reading

    func load() async {
        refreshes += 1
        let refresh = refreshes
        switch await host.apps(.app(slug: slug)) {
        case let .success(value):
            guard refresh == refreshes else {
                return
            }
            let read = SupervisorApp(value: value).applying(eventUpdate)
            app = .loaded(read)
            await loadStats(of: read)
            await findUpdateEntity(of: read)
        case let .failure(failure):
            if app.value == nil {
                if await askForRepository() {
                    return
                }
                app = .failed("Error loading app: \(failure.message ?? Self.unknownError)")
            }
        }
    }

    /// Whether the page asks to add the repository of its address, before it says that the app
    /// cannot be read: only when the store does not have that repository.
    private func askForRepository() async -> Bool {
        guard missingRepository == nil else {
            return true
        }
        guard let url = repositoryURL else {
            return false
        }
        repositoryURL = nil
        guard case let .success(value) = await host.apps(.store),
              !AppStore(value: value).repositories.contains(where: { $0.source == url }) else {
            return false
        }
        missingRepository = url
        return true
    }

    /// Adds the repository that was asked about, then reads the app again.
    func addMissingRepository(_ url: String) async {
        missingRepository = nil
        app = .loading
        if case let .failure(failure) = await host.apps(.addRepository(url: url)) {
            app = .failed(failure.message ?? Self.unknownError)
            return
        }
        await load()
    }

    func declineMissingRepository(strings: DashboardAppsStrings) {
        missingRepository = nil
        app = .failed(strings.myErrorRepositoryNotFound)
    }

    private func loadStats(of app: SupervisorApp) async {
        guard app.isInstalled, app.isRunning else {
            return
        }
        if case let .success(value) = await host.apps(.stats(slug: slug)) {
            stats = AppStats(value: value)
        }
    }

    private func findUpdateEntity(of app: SupervisorApp) async {
        guard app.isInstalled, let devices = await host.appsDevices() else {
            return
        }
        let entityDevices = host.context.hass.entities.compactMapValues(\.deviceId)
        updateEntityId = app.updateEntityId(devices: devices, entityDevices: entityDevices)
    }

    /// Takes the Supervisor's events in until the page goes (`_handleAppEvent`).
    func listen() async {
        for await value in host.appsEvents(.supervisorEvents) {
            guard let event = AppEvent(value: value) else {
                continue
            }
            switch event {
            case .store:
                await load()
            case let .app(eventSlug, update) where eventSlug == slug:
                eventUpdate.merge(update) { _, new in new }
                if let current = app.value {
                    app = .loaded(current.applying(update))
                }
            case let .job(eventSlug, _, isDone) where eventSlug == slug && isDone:
                await load()
            case .app, .job:
                break
            }
        }
    }

    // MARK: Actions

    /// Sends an action and reads the app again, or tells why it failed under the action's title.
    private func perform(
        _ action: AppAction,
        _ request: AppsServerRequest,
        failure title: String,
        offersLogs: Bool = false
    ) async -> Bool {
        running = action
        defer {
            running = nil
        }
        if case let .failure(failure) = await host.apps(request) {
            notice = AppNotice(title: title, text: failure.message ?? Self.unknownError, offersLogs: offersLogs)
            return false
        }
        return true
    }

    /// Installs the app (`_installClicked`); what the Supervisor says of a failure is told with
    /// the way to its logs, where it says more.
    func install(strings: DashboardAppsStrings) async {
        let title = strings.dashboardActionErrorInstall
        if await perform(.install, .install(slug: slug), failure: title, offersLogs: true) {
            await load()
        }
    }

    /// Starts the app once the Supervisor says its saved options are valid (`_startClicked`).
    func start(strings: DashboardAppsStrings) async {
        running = .start
        switch await host.apps(.validateOptions(slug: slug)) {
        case let .success(value):
            let validation = AppOptionsValidation(value: value)
            if !validation.isValid {
                running = nil
                invalidOptions = validation.summary
                return
            }
        case let .failure(failure):
            running = nil
            notice = AppNotice(
                title: strings.dashboardActionErrorValidateConfig,
                text: failure.message ?? Self.unknownError
            )
            return
        }
        if await perform(.start, .start(slug: slug), failure: strings.dashboardActionErrorStart) {
            await load()
        }
    }

    func stop(strings: DashboardAppsStrings) async {
        guard !isLocked else {
            return
        }
        if await perform(.stop, .stop(slug: slug), failure: strings.dashboardActionErrorStop) {
            stats = nil
            await load()
        }
    }

    func restart(strings: DashboardAppsStrings) async {
        guard !isLocked else {
            return
        }
        let title = strings.dashboardActionErrorRestart
        if await perform(.restart, .restart(slug: slug), failure: title) {
            await load()
        }
    }

    func rebuild(strings: DashboardAppsStrings) async {
        _ = await perform(
            .rebuild,
            .rebuild(slug: slug),
            failure: strings.dashboardActionErrorRebuild
        )
    }

    /// Uninstalls the app, with its configuration folder when asked: only ever called once the
    /// page has asked (`_uninstallClicked`).
    func uninstall(removesConfiguration: Bool, strings: DashboardAppsStrings) async {
        guard !isLocked else {
            return
        }
        isUninstalling = true
        error = nil
        defer {
            isUninstalling = false
        }
        let request = AppsServerRequest.uninstall(slug: slug, removesConfiguration: removesConfiguration)
        if await perform(.uninstall, request, failure: strings.dashboardActionErrorUninstall) {
            isGone = true
        }
    }

    /// Changes one of the app's settings (the page's switches), and reads the app again.
    func set(_ change: AppOptionChange, strings: DashboardAppsStrings) async {
        await save(.setOption(slug: slug, change), strings: strings)
    }

    /// Turns protection mode on or off (`_protectionToggled`).
    func setProtected(_ isProtected: Bool, strings: DashboardAppsStrings) async {
        await save(.setProtected(slug: slug, isProtected), strings: strings)
    }

    private func save(_ request: AppsServerRequest, strings: DashboardAppsStrings) async {
        guard !isLocked else {
            return
        }
        error = nil
        switch await host.apps(request) {
        case .success:
            await load()
        case let .failure(failure):
            error = strings.dashboardFailedToSave(failure.message ?? Self.unknownError)
        }
    }

    /// The changelog between the version installed and the latest, or why it could not be read.
    func changelog(strings: DashboardAppsStrings) async -> String? {
        switch await host.apps(.changelog(slug: slug)) {
        case let .success(value):
            return app.value?.changelog(from: value.stringValue ?? "")
        case let .failure(failure):
            notice = AppNotice(
                title: strings.dashboardActionErrorGetChangelog,
                text: failure.message ?? Self.unknownError
            )
            return nil
        }
    }

    /// Opens the app's own interface: through the server for an app with ingress, which is a web
    /// page the host frames, or at the app's own address.
    func openInterface() async {
        guard let app = app.value else {
            return
        }
        if app.showsIngressUI {
            host.context.perform(.navigate(path: AppsRoute.interfaceAddress(slug: slug)))
        } else if let serverHost = await host.serverURL("/")?.host, let address = app.webUIAddress(host: serverHost) {
            host.context.perform(.openURL(address))
        }
    }
}
