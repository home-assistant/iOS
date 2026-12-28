import Foundation
import Shared
import UIKit

/// Drives the handoff on whichever side this build is. The new app mints a session, asks the previous
/// app for its setup and applies what comes back; the previous app hands control to the transfer
/// screen on request, packages its setup, and stays on that screen until the app is deleted.
@MainActor
final class AppMigrationCoordinator: ObservableObject {
    static let shared = AppMigrationCoordinator()
    static let handoffDidChange = Notification.Name("AppMigrationCoordinator.handoffDidChange")

    let role: AppMigrationRole
    private let dependencies: AppMigrationCoordinatorDependencies

    @Published private(set) var importState: AppMigrationImportState? {
        didSet {
            updateScreenLock()
            if oldValue?.isConfirmingReplacement != importState?.isConfirmingReplacement {
                NotificationCenter.default.post(name: Self.handoffDidChange, object: nil)
            }
        }
    }

    @Published private(set) var completedSummary: AppMigrationSummary? {
        didSet { updateScreenLock() }
    }

    /// The previous app confirmed it wiped itself after this app asked it to.
    @Published private(set) var previousAppErased = false
    @Published private(set) var exportRequest: AppMigrationSession?
    private(set) var exportStartedHere = false
    @Published private(set) var exportState: AppMigrationExportState = .idle {
        didSet { updateScreenLock() }
    }

    @Published private(set) var handoffPhase: AppMigrationHandoffPhase? {
        didSet { updateScreenLock() }
    }

    private var session: AppMigrationSession?
    /// Opened and verified, waiting for the user to let it replace what this app already holds.
    private var pendingPayload: AppMigrationPayload?

    init(dependencies: AppMigrationCoordinatorDependencies = .init()) {
        self.dependencies = dependencies
        self.role = dependencies.role
        self.handoffPhase = AppMigrationHandoffStore.load()
        switch handoffPhase {
        case let .requested(request, startedHere):
            self.exportRequest = request
            self.exportStartedHere = startedHere
        case .handedOff:
            self.exportState = .handedOff
        case .erased:
            self.exportState = .erased
        case nil:
            break
        }
        updateScreenLock()
    }

    /// A transfer in flight must not be cut short by auto-lock: the previous app from the takeover
    /// until it has packaged, the new app from the request until the user leaves the completion screens.
    var keepsScreenOn: Bool {
        switch role {
        case .newApp:
            return importState != nil || completedSummary != nil
        case .previousApp:
            if case .requested = handoffPhase {
                return true
            }
            return exportState == .preparing
        }
    }

    private func updateScreenLock() {
        UIApplication.shared.isIdleTimerDisabled = keepsScreenOn || Current.kiosk.shouldKeepScreenOn
    }

    /// The previous app once its setup has left: nothing of its own may reach the server any more.
    var hasHandedOff: Bool {
        switch handoffPhase {
        case .handedOff, .erased: true
        case .requested, nil: false
        }
    }

    var isPreviousAppInstalled: Bool {
        role == .newApp && dependencies.canOpen(AppMigrationRole.previousApp.baseURL)
    }

    var isNewAppInstalled: Bool {
        role == .previousApp && dependencies.canOpen(AppMigrationRole.newApp.baseURL)
    }

    var exportSummary: AppMigrationSummary {
        AppMigrationSummary(serverNames: Current.servers.all.map(\.info.name))
    }

    /// Runs before anything connects at launch, so a relaunch during or after a handoff stays silent.
    func restoreHandoffIfNeeded() {
        guard role == .previousApp, handoffPhase != nil else { return }
        HomeAssistantAPI.connectionsSuspended = true
    }

    /// Runs once Firebase is configured on a launch after the handoff: the token this app may have
    /// been given back must go, and the app does not register for a new one.
    func releasePushRegistrationIfHandedOff() {
        guard hasHandedOff else { return }
        dependencies.releasePushRegistration()
    }

    @discardableResult
    func handle(url: URL) -> Bool {
        guard let link = AppMigrationLink(url: url) else { return false }
        switch (role, link) {
        case let (.newApp, .payloadReady(sessionID, key)):
            if let key {
                receiveTransferStartedByPreviousApp(sessionID: sessionID, keyString: key)
            } else {
                receivePayload(sessionID: sessionID)
            }
        case let (.newApp, .declined(sessionID, reason)):
            guard currentSession()?.id == sessionID else { return false }
            let error: AppMigrationError = reason == .previousAppErased ? .previousAppErased : .declined
            importState = .failed(message: error.localizedDescription)
        case let (.newApp, .restart(sessionID)):
            guard sessionID == AppMigrationSessionStore.loadCompleted() else { return false }
            restartImport()
        case let (.newApp, .erased(sessionID)):
            guard sessionID == AppMigrationSessionStore.loadCompleted() else { return false }
            previousAppErased = true
        case let (.previousApp, .request(requested)):
            if case .erased = handoffPhase {
                let declined = AppMigrationLink.declined(sessionID: requested.id, reason: .previousAppErased)
                Task { _ = await dependencies.open(declined.url(to: .newApp)) }
            } else {
                enterTakeover(with: requested, startedHere: false)
            }
        case let (.previousApp, .erase(sessionID)):
            eraseAfterHandoff(sessionID: sessionID)
        case let (.previousApp, .declined(sessionID, _)):
            guard case .handedOff(sessionID) = handoffPhase else { return false }
            leaveTakeover()
            dependencies.restorePushRegistration()
        default:
            return false
        }
        return true
    }

    // MARK: New app

    func startImport() {
        let session = AppMigrationSession.make()
        self.session = session
        AppMigrationSessionStore.save(session)
        completedSummary = nil
        previousAppErased = false
        importState = .openingPreviousApp
        openPreviousApp()
    }

    func openPreviousApp() {
        guard let session = currentSession() else { return }
        Task {
            if await !dependencies.open(AppMigrationLink.request(session).url(to: .previousApp)) {
                importState = .failed(message: AppMigrationError.previousAppUnavailable.localizedDescription)
            }
        }
    }

    func cancelImport() {
        session = nil
        pendingPayload = nil
        AppMigrationSessionStore.clear()
        importState = nil
    }

    /// The user chose the transfer over what this app already held.
    func replaceExistingSetup() {
        guard let payload = pendingPayload, importState?.isConfirmingReplacement == true else { return }
        pendingPayload = nil
        wipeLocalData()
        Current.onboardingObservation.needed(.logout)
        let started = Current.date()
        Task {
            do {
                try await apply(payload, started: started)
            } catch {
                Current.Log.error("App migration import failed: \(error)")
                importState = .failed(message: error.localizedDescription)
            }
        }
    }

    /// The user kept what this app already had: the payload is dropped, and the previous app, waiting
    /// on its handed-off screen, is told to carry on as before.
    func keepExistingSetup() {
        guard let session = currentSession(), importState?.isConfirmingReplacement == true else { return }
        cancelImport()
        Task {
            _ = await dependencies
                .open(AppMigrationLink.declined(sessionID: session.id, reason: nil).url(to: .previousApp))
        }
    }

    func finishImport() {
        completedSummary = nil
        previousAppErased = false
        cancelImport()
    }

    /// Sends the user over to the previous app so it wipes what it still holds; it comes straight back.
    func erasePreviousApp() {
        guard let sessionID = AppMigrationSessionStore.loadCompleted() else { return }
        Task { _ = await dependencies.open(AppMigrationLink.erase(sessionID: sessionID).url(to: .previousApp)) }
    }

    private func currentSession() -> AppMigrationSession? {
        if session == nil {
            session = AppMigrationSessionStore.load()
        }
        return session
    }

    /// The previous app minted the session itself, so the key arrives with the payload. Anything this
    /// app already holds gives way: the user chose the transfer over there, on the setup that matters.
    private func receiveTransferStartedByPreviousApp(sessionID: UUID, keyString: String) {
        guard let session = AppMigrationSession(id: sessionID, keyString: keyString) else {
            importState = .failed(message: AppMigrationError.wrongSession.localizedDescription)
            return
        }
        self.session = session
        AppMigrationSessionStore.save(session)
        completedSummary = nil
        receivePayload(sessionID: sessionID, replacingExistingSetup: true)
    }

    /// Whatever this app already holds only gives way once the payload has been opened and matched
    /// to the session: a stray link must not be able to wipe a configured app.
    private func receivePayload(sessionID: UUID, replacingExistingSetup: Bool = false) {
        guard let session = currentSession(), session.id == sessionID else {
            importState = .failed(message: AppMigrationError.wrongSession.localizedDescription)
            return
        }
        let started = Current.date()
        importState = .receiving
        Current.Log.info("App migration import: reading the payload for session \(sessionID)")
        guard let sealed = AppMigrationPasteboard.take() else {
            importState = .failed(message: AppMigrationError.noPayload.localizedDescription)
            return
        }
        Task {
            do {
                let payload = try await Task.detached {
                    let data = try AppMigrationCrypto.open(sealed, key: session.key)
                    return try JSONDecoder().decode(AppMigrationPayload.self, from: data)
                }.value
                guard payload.sessionID == sessionID else { throw AppMigrationError.wrongSession }
                if replacingExistingSetup, !Current.servers.all.isEmpty {
                    pendingPayload = payload
                    importState = .confirmingReplacement(
                        existingServerNames: Current.servers.all.map(\.info.name),
                        incomingServerNames: payload.serverNames
                    )
                    return
                }
                try await apply(payload, started: started)
            } catch {
                Current.Log.error("App migration import failed: \(error)")
                importState = .failed(message: error.localizedDescription)
            }
        }
    }

    private func apply(_ payload: AppMigrationPayload, started: Date) async throws {
        importState = .applying
        Current.Log.info("App migration import: applying \(payload.database.count) database bytes")
        let summary = try await Task.detached {
            try AppMigrationImporter().apply(payload)
        }.value
        await pace(from: started)
        AppMigrationSessionStore.clear()
        AppMigrationSessionStore.saveCompleted(payload.sessionID)
        session = nil
        importState = nil
        completedSummary = summary
        dependencies.keepRegistrations(Current.servers.all)
        dependencies.adoptPushRegistration()
    }

    /// The previous app asked to redo the transfer: drop everything received so far, then request again.
    private func restartImport() {
        wipeLocalData()
        completedSummary = nil
        startImport()
        Current.onboardingObservation.needed(.logout)
    }

    // MARK: Previous app

    /// Starts the transfer from this app's own announcement. Only possible once the new app is on the
    /// device; the caller sends the user to the App Store otherwise.
    @discardableResult
    func beginTransferFromThisApp() -> Bool {
        guard isNewAppInstalled else { return false }
        enterTakeover(with: AppMigrationSession.make(), startedHere: true)
        return true
    }

    func transfer() {
        guard let request = exportRequest else { return }
        exportState = .preparing
        Task {
            do {
                let started = Current.date()
                Current.Log.info("App migration export: collecting permissions")
                let grantedPermissions = await AppMigrationGrantedPermissions.current()
                Current.Log.info("App migration export: packaging (\(grantedPermissions.count) permissions held)")
                let sealed = try await Task.detached {
                    let payload = try AppMigrationExporter().makePayload(
                        sessionID: request.id,
                        grantedPermissions: grantedPermissions
                    )
                    let data = try JSONEncoder().encode(payload)
                    return try AppMigrationCrypto.seal(data, key: request.key)
                }.value
                Current.Log.info("App migration export: sealed \(sealed.count) bytes")
                await pace(from: started)
                AppMigrationPasteboard.write(sealed)
                let key = exportStartedHere ? request.keyString : nil
                Current.Log.info("App migration export: opening the new app (key attached: \(key != nil))")
                let opened = await dependencies
                    .open(AppMigrationLink.payloadReady(sessionID: request.id, key: key).url(to: .newApp))
                Current.Log.info("App migration export: new app opened: \(opened)")
                if opened {
                    exportState = .handedOff
                    setHandoffPhase(.handedOff(sessionID: request.id))
                    dependencies.releasePushRegistration()
                } else {
                    AppMigrationPasteboard.clear()
                    exportState = .failed(message: AppMigrationError.newAppUnavailable.localizedDescription)
                }
            } catch {
                Current.Log.error("App migration export failed: \(error)")
                exportState = .failed(message: error.localizedDescription)
            }
        }
    }

    func openNewApp() {
        Task { _ = await dependencies.open(AppMigrationRole.newApp.baseURL) }
    }

    /// The new app has the setup from this very session and asked for this one to be emptied: wipe
    /// everything, remember that across relaunches, and hand the user back.
    private func eraseAfterHandoff(sessionID: UUID) {
        guard case .handedOff(sessionID) = handoffPhase else { return }
        wipeLocalData()
        dependencies.refreshLocalPushManagers()
        exportState = .erased
        setHandoffPhase(.erased(sessionID: sessionID))
        Task {
            try? await Task.sleep(for: .seconds(dependencies.erasedReadDuration))
            _ = await dependencies.open(AppMigrationLink.erased(sessionID: sessionID).url(to: .newApp))
        }
    }

    func transferAgain() {
        guard case let .handedOff(sessionID) = handoffPhase else { return }
        Task { _ = await dependencies.open(AppMigrationLink.restart(sessionID: sessionID).url(to: .newApp)) }
    }

    /// Leaves the takeover for now: tells the new app, forgets the handoff and lets this app reconnect.
    func declineExport() {
        if let request = exportRequest, !exportStartedHere {
            Task {
                _ = await dependencies
                    .open(AppMigrationLink.declined(sessionID: request.id, reason: nil).url(to: .newApp))
            }
        }
        leaveTakeover()
    }

    private func leaveTakeover() {
        exportRequest = nil
        exportStartedHere = false
        exportState = .idle
        setHandoffPhase(nil)
        resumeConnections()
    }

    private func enterTakeover(with request: AppMigrationSession, startedHere: Bool) {
        exportRequest = request
        exportStartedHere = startedHere
        exportState = .idle
        suspendConnections()
        closeOtherWindows()
        dependencies.dismissPresentedContent()
        setHandoffPhase(.requested(request, startedHere: startedHere))
    }

    private func setHandoffPhase(_ phase: AppMigrationHandoffPhase?) {
        handoffPhase = phase
        AppMigrationHandoffStore.save(phase)
        NotificationCenter.default.post(name: Self.handoffDidChange, object: nil)
    }

    private func suspendConnections() {
        HomeAssistantAPI.connectionsSuspended = true
        Current.modelManager.unsubscribe()
        for api in Current.apis {
            api.connection.disconnect()
        }
        dependencies.refreshLocalPushManagers()
        Current.sceneManager.webViewControllerPromise.done { [weak self] controller in
            guard self?.handoffPhase != nil, let webView = controller.webView else { return }
            webView.stopLoading()
            webView.load(URLRequest(url: URL(string: "about:blank")!))
        }
    }

    private func resumeConnections() {
        HomeAssistantAPI.connectionsSuspended = false
        Current.modelManager.subscribe(isAppInForeground: { UIApplication.shared.applicationState == .active })
        for api in Current.apis {
            _ = api.Connect(reason: .warm)
        }
        dependencies.refreshLocalPushManagers()
        Current.sceneManager.webViewControllerPromise.done { controller in
            controller.loadActiveURLIfNeeded()
        }
    }

    private func wipeLocalData() {
        for api in Current.apis {
            api.connection.disconnect()
        }
        let identifiers = Current.servers.all.map(\.identifier)
        Current.servers.removeAll()
        Current.resetAPICache(for: identifiers)
        resetStores()
    }

    /// Mac Catalyst keeps the window showing the transfer and closes every other one.
    private func closeOtherWindows() {
        guard Current.isCatalyst else { return }
        let windowScenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let webViewScenes = windowScenes.filter {
            SceneActivity(configurationName: $0.session.configuration.name ?? "") == .webView
        }
        let keep = webViewScenes.first { $0.activationState == .foregroundActive } ?? webViewScenes.first
        for scene in windowScenes where scene !== keep {
            UIApplication.shared.requestSceneSessionDestruction(scene.session, options: nil, errorHandler: nil)
        }
    }

    /// The work finishes well inside the progress script, so each side holds until the script has
    /// played out and the user has read what moved.
    private func pace(from start: Date) async {
        let remaining = dependencies.pacing - Current.date().timeIntervalSince(start)
        guard remaining > 0 else { return }
        try? await Task.sleep(for: .seconds(remaining))
    }
}
