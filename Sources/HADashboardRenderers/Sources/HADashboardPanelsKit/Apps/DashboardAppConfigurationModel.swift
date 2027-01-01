import HADashboardUIKit
import SwiftUI

/// What an app's configuration page shows and saves (`supervisor-app-config-tab` and its three
/// cards): the app's own options, its ports and its audio devices, each saved on its own as the
/// frontend saves it, with the restart the frontend then suggests for an app that runs.
@MainActor
final class DashboardAppConfigurationModel<Host: DashboardAppsHost>: ObservableObject {
    @Published private(set) var app: DashboardSystemLoadState<SupervisorApp> = .loading
    /// Whether a system-managed app's settings were taken over for this visit.
    @Published var isControlEnabled = false
    @Published var notice: AppNotice?
    /// Whether the page asks to restart the app, after something was saved while it runs.
    @Published var isSuggestingRestart = false

    // The options
    @Published var options: [String: HADashboardValue] = [:]
    @Published var optionsText = ""
    @Published var isEditingText = false
    @Published var showsUnusedOptions = false
    @Published private(set) var optionsError: String?
    @Published private(set) var isSavingOptions = false

    // The ports
    @Published var ports: [String: Int?] = [:]
    @Published var showsDisabledPorts = false
    @Published private(set) var networkError: String?
    @Published private(set) var isSavingNetwork = false

    // The audio devices
    @Published private(set) var inputDevices: [AppAudioDevice] = []
    @Published private(set) var outputDevices: [AppAudioDevice] = []
    @Published var input = AppAudioDevice.defaultId
    @Published var output = AppAudioDevice.defaultId
    @Published private(set) var audioError: String?
    @Published private(set) var isSavingAudio = false

    let host: Host
    let slug: String
    private var hasReadAudio = false

    init(host: Host, slug: String) {
        self.host = host
        self.slug = slug
    }

    private static var unknownError: String { "Unknown error, see supervisor logs" }

    /// Whether the settings are held back: a system-managed app's until they are taken over.
    var isLocked: Bool {
        app.value?.isSystemManaged == true && !isControlEnabled
    }

    /// Whether the options can be shown as a form (`_canShowSchema`).
    var canShowForm: Bool {
        AppOptionsSchema.canShowForm(app.value?.schema)
    }

    /// What the text the options are edited as reads as; `nil` when it is not valid.
    var editedOptions: [String: HADashboardValue]? {
        isEditingText ? AppOptionsSchema.options(fromText: optionsText) : options
    }

    /// Whether the options differ from the saved ones, and can be saved.
    var canSaveOptions: Bool {
        guard !isLocked, let edited = editedOptions else {
            return false
        }
        return edited != app.value?.options
    }

    var canSaveNetwork: Bool {
        !isLocked && ports != (app.value?.network ?? [:])
    }

    // MARK: Reading

    func load(strings: DashboardAppsStrings) async {
        switch await host.apps(.app(slug: slug)) {
        case let .success(value):
            let read = SupervisorApp(value: value)
            let isFirst = app.value == nil
            app = .loaded(read)
            options = read.options
            optionsText = AppOptionsSchema.text(of: read.options)
            if isFirst {
                isEditingText = !AppOptionsSchema.canShowForm(read.schema)
            }
            ports = read.network ?? [:]
            input = read.audioInput ?? AppAudioDevice.defaultId
            output = read.audioOutput ?? AppAudioDevice.defaultId
            if read.hasAudio {
                await loadAudio(strings: strings)
            }
        case let .failure(failure):
            if app.value == nil {
                app = .failed("Error loading app: \(failure.message ?? Self.unknownError)")
            }
        }
    }

    private func loadAudio(strings: DashboardAppsStrings) async {
        guard !hasReadAudio else {
            return
        }
        hasReadAudio = true
        let noDevice = AppAudioDevice(id: AppAudioDevice.defaultId, name: strings.configurationAudioDefault)
        switch await host.apps(.audioHardware) {
        case let .success(value):
            inputDevices = [noDevice] + AppAudioDevice.list("input", from: value)
            outputDevices = [noDevice] + AppAudioDevice.list("output", from: value)
        case .failure:
            audioError = strings.configurationAudioFailedToLoadHardware
            inputDevices = [noDevice]
            outputDevices = [noDevice]
        }
    }

    /// Switches between the form and the text, each starting from what the other held.
    func toggleText() {
        if isEditingText {
            if let edited = AppOptionsSchema.options(fromText: optionsText) {
                options = edited
            }
        } else {
            optionsText = AppOptionsSchema.text(of: options)
        }
        isEditingText.toggle()
    }

    // MARK: Saving

    /// Saves the options once the Supervisor says they are valid (`_saveTapped`).
    func saveOptions(strings: DashboardAppsStrings) async {
        guard canSaveOptions, let edited = editedOptions else {
            return
        }
        isSavingOptions = true
        optionsError = nil
        defer {
            isSavingOptions = false
        }
        let value = HADashboardValue.object(edited)
        switch await host.apps(.validateOptions(slug: slug, options: value)) {
        case let .success(answer):
            let validation = AppOptionsValidation(value: answer)
            guard validation.isValid else {
                optionsError = strings.dashboardFailedToSave(validation.message)
                return
            }
        case let .failure(failure):
            optionsError = strings.dashboardFailedToSave(failure.message ?? Self.unknownError)
            return
        }
        if case let .failure(failure) = await host.apps(.setOptions(slug: slug, options: value)) {
            optionsError = strings.dashboardFailedToSave(failure.message ?? Self.unknownError)
            return
        }
        await saved(strings: strings)
    }

    /// Puts the options back to their defaults: only ever called once the page has asked
    /// (`_resetTapped`).
    func resetOptions(strings: DashboardAppsStrings) async {
        guard !isLocked else {
            return
        }
        optionsError = nil
        if case let .failure(failure) = await host.apps(.setOptions(slug: slug, options: nil)) {
            optionsError = strings.dashboardFailedToReset(failure.message ?? Self.unknownError)
            return
        }
        await load(strings: strings)
    }

    func saveNetwork(strings: DashboardAppsStrings) async {
        guard canSaveNetwork else {
            return
        }
        await sendNetwork(ports, failure: strings.dashboardFailedToSave, strings: strings)
    }

    func resetNetwork(strings: DashboardAppsStrings) async {
        guard !isLocked else {
            return
        }
        await sendNetwork(nil, failure: strings.dashboardFailedToReset, strings: strings)
    }

    private func sendNetwork(
        _ ports: [String: Int?]?,
        failure: (String) -> String,
        strings: DashboardAppsStrings
    ) async {
        isSavingNetwork = true
        networkError = nil
        defer {
            isSavingNetwork = false
        }
        if case let .failure(refusal) = await host.apps(.setNetwork(slug: slug, ports: ports)) {
            networkError = failure(refusal.message ?? Self.unknownError)
            return
        }
        await saved(strings: strings)
    }

    func saveAudio(strings: DashboardAppsStrings) async {
        guard !isLocked else {
            return
        }
        isSavingAudio = true
        audioError = nil
        defer {
            isSavingAudio = false
        }
        let request = AppsServerRequest.setAudio(
            slug: slug,
            input: AppAudioDevice.saved(input),
            output: AppAudioDevice.saved(output)
        )
        if case .failure = await host.apps(request) {
            audioError = strings.configurationAudioFailedToSave
            return
        }
        await saved(strings: strings)
    }

    /// After a save: the app is read again, and a restart suggested when it runs
    /// (`suggestSupervisorAppRestart`).
    private func saved(strings: DashboardAppsStrings) async {
        let wasRunning = app.value?.isRunning == true
        await load(strings: strings)
        if wasRunning {
            isSuggestingRestart = true
        }
    }

    /// Restarts the app, once the page's question was answered with a yes.
    func restart(strings: DashboardAppsStrings) async {
        if case let .failure(failure) = await host.apps(.restart(slug: slug)) {
            notice = AppNotice(
                title: strings.dashboardFailedToRestart(app.value?.name ?? slug),
                text: failure.message ?? Self.unknownError
            )
        }
    }
}
