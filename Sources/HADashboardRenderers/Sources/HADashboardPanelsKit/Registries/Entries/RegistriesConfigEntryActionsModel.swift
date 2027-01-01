import HADashboardUIKit
import SwiftUI

/// Runs the menus of integrations' entries (`ha-config-entry-row`): reads what each menu is
/// decided on, asks before what the frontend asks before, sends what was chosen, and says what the
/// server answered. A page owns one for all the entries it lists, outside the menus themselves: a
/// menu's own content is gone as soon as it closes, and with it anything it would present.
@MainActor
final class RegistriesConfigEntryActionsModel: ObservableObject {
    /// Each entry in full, by its id, once read.
    @Published private(set) var details: [String: RegistriesConfigEntryDetails] = [:]
    /// The integrations that hand out diagnostics for an entry.
    @Published private(set) var diagnosticsDomains: Set<String> = []
    /// The sub-entries of the entries that have any, by the entry's id.
    @Published private(set) var subentries: [String: [RegistriesSubentry]] = [:]
    /// What is asked or said now.
    @Published var alert: RegistriesConfigEntryAlert?
    /// The name being typed in the alert that renames.
    @Published var name = ""
    /// The entry whose system options are open.
    @Published var systemOptions: RegistriesConfigEntryDetails?
    /// The flow that sets an entry up again.
    @Published var flow: DataEntryFlowStart?
    /// The signed address of diagnostics to open, which the page opens and clears.
    @Published var download: URL?
    /// Whether a request is on its way, which keeps the menus from sending another.
    @Published private(set) var isSending = false
    /// The integration an entry of was deleted, once nothing about that is asked or said any more.
    @Published var deletedDomain: String?

    private let send: (RegistriesServerRequest) async -> Result<HADashboardValue, DashboardPanelError>
    private let sendFlow: (DataEntryFlowServerRequest) async -> Result<HADashboardValue, DashboardPanelError>
    private let serverURL: (String) async -> URL?
    private let read: () async -> [RegistriesConfigEntryDetails]
    private var waiting: [RegistriesConfigEntryAlert] = []
    /// What ``deletedDomain`` becomes once the alerts are gone.
    private var untoldDomain: String?
    /// Whether an alert that waited is about to be shown.
    private var isPresentingLater = false
    /// Called after the server changed something, for the page to read it again.
    var onChange: () -> Void = {}

    /// - Parameter read: Reads the entries the menus are for, in full.
    init(host: some DashboardRegistriesHost, read: @escaping () async -> [RegistriesConfigEntryDetails]) {
        self.send = { await host.registries($0) }
        self.sendFlow = { await host.dataEntryFlow($0) }
        self.serverURL = { await host.serverURL($0) }
        self.read = read
    }

    /// The model of one entry's menu, which reads that entry alone (`config_entries/get_single`).
    convenience init(host: some DashboardRegistriesHost, entryId: String) {
        self.init(host: host) {
            guard case let .success(value) = await host.registries(.configEntry(entryId: entryId)),
                  let details = RegistriesConfigEntryDetails(value: value) else {
                return []
            }
            return [details]
        }
    }

    /// The model of a page that lists entries, which reads them all at once (`config_entries/get`)
    /// and keeps those the page shows.
    convenience init(
        host: some DashboardRegistriesHost,
        keeping isShown: @escaping (ConfigEntry) -> Bool
    ) {
        self.init(host: host) {
            guard case let .success(value) = await host.config(.configEntries(types: [])) else {
                return []
            }
            return RegistriesConfigEntryDetails.list(from: value).filter { isShown($0.entry) }
        }
    }

    // MARK: Reading

    /// Reads the entries, which integrations hand out diagnostics, and the sub-entries of the
    /// entries that have any.
    func load() async {
        let entries = await read()
        details = Dictionary(entries.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        if case let .success(value) = await send(.diagnosticsHandlers) {
            diagnosticsDomains = Set(
                RegistriesDiagnosticsHandler.list(from: value).filter(\.handlesConfigEntry).map(\.domain)
            )
        }
        var found: [String: [RegistriesSubentry]] = [:]
        for entry in entries where entry.subentryCount > 0 {
            if case let .success(value) = await send(.subentries(entryId: entry.id)) {
                found[entry.id] = RegistriesSubentry.list(from: value)
            }
        }
        subentries = found
    }

    /// What an entry's menu offers. Until the entry is read in full, only what any entry offers.
    func actions(for entry: ConfigEntry) -> [RegistriesConfigEntryAction] {
        RegistriesConfigEntryAction.actions(
            for: details[entry.entryId] ?? RegistriesConfigEntryDetails(
                entry: entry,
                disabledBy: entry.isDisabled ? .user : nil
            ),
            hasDiagnostics: diagnosticsDomains.contains(entry.domain)
        )
    }

    // MARK: The menu

    func perform(_ action: RegistriesConfigEntryAction, on entry: ConfigEntry) {
        switch action {
        case .rename:
            name = details[entry.entryId]?.entry.title ?? entry.title
            present(.rename(entry))
        case .copy:
            UIPasteboard.general.string = entry.entryId
        case .systemOptions:
            systemOptions = details[entry.entryId] ?? RegistriesConfigEntryDetails(entry: entry)
        case .disable:
            present(.confirmDisable(entry))
        case .reload:
            run { await self.reload(entry) }
        case .diagnostics:
            run { await self.open(RegistriesServerRequest.diagnosticsPath(entryId: entry.entryId)) }
        case .reconfigure:
            run { await self.reconfigure(entry) }
        case .enable:
            run { await self.setEnabled(true, entry: entry) }
        case .delete:
            run { await self.askToDelete(entry) }
        }
    }

    func rename(_ subentry: RegistriesSubentry, of entry: ConfigEntry) {
        name = subentry.title
        present(.renameSubentry(entry, subentry))
    }

    func delete(_ subentry: RegistriesSubentry, of entry: ConfigEntry) {
        present(.confirmDeleteSubentry(entry, subentry))
    }

    /// Goes ahead with what an alert asked about.
    func confirm(_ alert: RegistriesConfigEntryAlert) {
        switch alert {
        case let .rename(entry):
            change(RegistriesConfigEntryEditor.renameRequest(name, entryId: entry.entryId))
        case let .renameSubentry(entry, subentry):
            change(RegistriesConfigEntryEditor.renameRequest(
                name,
                entryId: entry.entryId,
                subentryId: subentry.subentryId
            ))
        case let .confirmDisable(entry):
            run { await self.setEnabled(false, entry: entry) }
        case let .confirmDelete(entry, credentialsId):
            run { await self.delete(entry, credentialsId: credentialsId) }
        case let .confirmDeleteSubentry(entry, subentry):
            change(.deleteSubentry(entryId: entry.entryId, subentryId: subentry.subentryId))
        case let .confirmDeleteCredentials(id):
            run {
                if case let .failure(error) = await self.send(.deleteApplicationCredential(id: id)) {
                    self.present(.failure(.deletingCredentials, message: error.message ?? ""))
                }
            }
        case .notice, .failure:
            break
        }
    }

    /// An alert went away: the next one that waited is shown, once the first is off the screen.
    func dismissed() {
        alert = nil
        guard !waiting.isEmpty || untoldDomain != nil else {
            return
        }
        let next = waiting.isEmpty ? nil : waiting.removeFirst()
        isPresentingLater = true
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 400_000_000)
            self.isPresentingLater = false
            if let next {
                self.present(next)
            } else {
                self.tellDeletedDomain()
            }
        }
    }

    /// Tells of it once nothing else is asked, said or sent: what comes of that would be shown at the same time
    /// as what the page then offers.
    private func tellDeletedDomain() {
        if alert == nil, waiting.isEmpty, !isPresentingLater, !isSending, let untoldDomain {
            self.untoldDomain = nil
            deletedDomain = untoldDomain
        }
    }

    /// The server took a change made in a sheet: everything is read again.
    func changed() {
        run { await self.finish() }
    }

    // MARK: What each action does

    private func present(_ next: RegistriesConfigEntryAlert) {
        if alert == nil {
            alert = next
        } else {
            waiting.append(next)
        }
    }

    private func run(_ work: @escaping @MainActor () async -> Void) {
        guard !isSending else {
            return
        }
        isSending = true
        Task { @MainActor in
            await work()
            self.isSending = false
            self.tellDeletedDomain()
        }
    }

    /// Sends a change that answers nothing worth saying, and says what went wrong if it failed.
    private func change(_ request: RegistriesServerRequest) {
        run {
            if case let .failure(error) = await self.send(request) {
                self.present(.failure(.other, message: error.message ?? ""))
                return
            }
            await self.finish()
        }
    }

    private func finish() async {
        await load()
        onChange()
    }

    private func reload(_ entry: ConfigEntry) async {
        switch await send(.reloadConfigEntry(entryId: entry.entryId)) {
        case let .success(answer):
            present(.notice(RegistriesConfigEntryDetails.requiresRestart(answer) ? .reloadNeedsRestart : .reloaded))
            await finish()
        case let .failure(error):
            present(.failure(.other, message: error.message ?? ""))
        }
    }

    private func setEnabled(_ isEnabled: Bool, entry: ConfigEntry) async {
        let request: RegistriesServerRequest = isEnabled
            ? .enableConfigEntry(entryId: entry.entryId)
            : .disableConfigEntry(entryId: entry.entryId)
        switch await send(request) {
        case let .success(answer):
            if RegistriesConfigEntryDetails.requiresRestart(answer) {
                present(.notice(isEnabled ? .enableNeedsRestart : .disableNeedsRestart))
            }
            await finish()
        case let .failure(error):
            present(.failure(.enabling, message: error.message ?? ""))
        }
    }

    /// Reads which credentials the entry was set up with, as far as the server says, then asks.
    private func askToDelete(_ entry: ConfigEntry) async {
        var credentialsId: String?
        if case let .success(answer) = await send(.applicationCredentialsConfigEntry(entryId: entry.entryId)) {
            credentialsId = RegistriesApplicationCredential.credentialsId(ofEntry: answer)
        }
        present(.confirmDelete(entry, credentialsId: credentialsId))
    }

    private func delete(_ entry: ConfigEntry, credentialsId: String?) async {
        switch await send(.deleteConfigEntry(entryId: entry.entryId)) {
        case let .success(answer):
            if RegistriesConfigEntryDetails.requiresRestart(answer) {
                present(.notice(.deleteNeedsRestart))
            }
            if let credentialsId {
                present(.confirmDeleteCredentials(id: credentialsId))
            }
            await finish()
            untoldDomain = entry.domain
        case let .failure(error):
            present(.failure(.other, message: error.message ?? ""))
        }
    }

    /// Starts the flow that sets the entry up again and hands it to the flow's own pages.
    private func reconfigure(_ entry: ConfigEntry) async {
        let request = RegistriesConfigEntryEditor.reconfigureRequest(domain: entry.domain, entryId: entry.entryId)
        switch await sendFlow(request) {
        case let .success(answer):
            guard let step = DataEntryFlowStep(answer), !step.flowId.isEmpty, step.type != .abort else {
                present(.failure(.other, message: DataEntryFlowStep(answer)?.reason ?? ""))
                return
            }
            flow = .resume(type: .configFlow, flowId: step.flowId, handler: entry.domain)
        case let .failure(error):
            present(.failure(.other, message: error.message ?? ""))
        }
    }

    /// Signs a path of the server and hands its address over to be opened.
    private func open(_ path: String) async {
        guard let url = await RegistriesDiagnosticsDownload.url(of: path, send: send, serverURL: serverURL) else {
            present(.failure(.other, message: ""))
            return
        }
        download = url
    }
}
