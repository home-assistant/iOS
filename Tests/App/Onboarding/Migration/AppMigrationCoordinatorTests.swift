import Foundation
import HANetworking
@testable import HomeAssistant
import Security
@testable import Shared
import SharedTesting
import SnapshotTesting
import Testing

/// Both sides of the hand-off driven in one process: the links one coordinator asks iOS to open are
/// delivered to the other, the way the two apps hand each other control on a device.
@Suite(.sharedState)
@MainActor
struct AppMigrationCoordinatorTests {
    /// Stands in for iOS: records every link a coordinator opens and answers as the test decides.
    final class Opener {
        var opened: [URL] = []
        var answer: @MainActor (URL) async -> Bool = { _ in true }

        var links: [AppMigrationLink] {
            opened.compactMap(AppMigrationLink.init(url:))
        }

        func open(_ url: URL) async -> Bool {
            opened.append(url)
            return await answer(url)
        }
    }

    private static func make(
        role: AppMigrationRole,
        opener: Opener,
        canOpen: Bool = true,
        pacing: TimeInterval = 0,
        releasedPush: (() -> Void)? = nil,
        restoredPush: (() -> Void)? = nil,
        dismissedPresentedContent: (() -> Void)? = nil
    ) -> AppMigrationCoordinator {
        var dependencies = AppMigrationCoordinatorDependencies()
        dependencies.role = role
        dependencies.canOpen = { _ in canOpen }
        dependencies.open = { await opener.open($0) }
        dependencies.pacing = pacing
        dependencies.adoptPushRegistration = {}
        dependencies.releasePushRegistration = { releasedPush?() }
        dependencies.restorePushRegistration = { restoredPush?() }
        dependencies.refreshLocalPushManagers = {}
        dependencies.dismissPresentedContent = { dismissedPresentedContent?() }
        return AppMigrationCoordinator(dependencies: dependencies)
    }

    private func waitUntil(timeout: Duration = .seconds(20), _ condition: @MainActor () -> Bool) async -> Bool {
        let clock = ContinuousClock()
        let start = clock.now
        while clock.now - start < timeout {
            if condition() {
                return true
            }
            try? await Task.sleep(for: .milliseconds(50))
        }
        return condition()
    }

    private func expectEventually(
        timeout: Duration = .seconds(20),
        sourceLocation: SourceLocation = #_sourceLocation,
        _ condition: @MainActor () -> Bool
    ) async {
        let satisfied = await waitUntil(timeout: timeout, condition)
        #expect(satisfied, sourceLocation: sourceLocation)
    }

    /// Writes a generic password the way the app's keychain wrapper reads it back.
    private static func store(_ data: Data, service: String, account: String) throws {
        wipe(service: service, account: account)
        let status = SecItemAdd([
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecValueData as String: data,
        ] as CFDictionary, nil)
        try #require(status == errSecSuccess)
    }

    private static func wipe(service: String, account: String? = nil) {
        var query: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service]
        if let account {
            query[kSecAttrAccount as String] = account
        }
        SecItemDelete(query as CFDictionary)
    }

    private func reset() {
        AppMigrationHandoffStore.save(nil)
        AppMigrationSessionStore.clear()
        AppMigrationSessionStore.clearCompleted()
        AppMigrationPasteboard.clear()
        HomeAssistantAPI.connectionsSuspended = false
    }

    @Test func theNewAppStartsByAskingThePreviousAppAndCanGiveUp() async {
        reset()
        defer { reset() }
        let opener = Opener()
        let newApp = Self.make(role: .newApp, opener: opener)

        newApp.startImport()
        #expect(newApp.importState == .openingPreviousApp)
        #expect(newApp.keepsScreenOn)
        await expectEventually { opener.opened.count == 1 }
        let session = try? #require(AppMigrationSessionStore.load())
        #expect(opener.links.first == session.map { .request($0) })
        #expect(opener.opened.first?.scheme == AppMigrationRole.previousApp.urlScheme)

        newApp.openPreviousApp()
        await expectEventually { opener.opened.count == 2 }

        newApp.cancelImport()
        #expect(newApp.importState == nil)
        #expect(AppMigrationSessionStore.load() == nil)
        #expect(!newApp.keepsScreenOn)
    }

    @Test func aPreviousAppThatCannotBeOpenedFailsTheImport() async {
        reset()
        defer { reset() }
        let opener = Opener()
        opener.answer = { _ in false }
        let newApp = Self.make(role: .newApp, opener: opener, canOpen: false)
        #expect(!newApp.isPreviousAppInstalled)

        newApp.startImport()
        let expected = AppMigrationImportState
            .failed(message: AppMigrationError.previousAppUnavailable.localizedDescription)
        await expectEventually { newApp.importState == expected }
    }

    @Test func declinesAndStrayLinksAreMatchedToTheSession() throws {
        reset()
        defer { reset() }
        let opener = Opener()
        let newApp = Self.make(role: .newApp, opener: opener)
        newApp.startImport()
        let session = try #require(AppMigrationSessionStore.load())

        #expect(!newApp.handle(url: AppMigrationLink.declined(sessionID: UUID()).url(to: .newApp)))
        #expect(newApp.handle(url: AppMigrationLink.declined(sessionID: session.id).url(to: .newApp)))
        #expect(newApp.importState == .failed(message: AppMigrationError.declined.localizedDescription))

        #expect(!newApp.handle(url: AppMigrationLink.restart(sessionID: UUID()).url(to: .newApp)))
        #expect(newApp.handle(url: AppMigrationLink.payloadReady(sessionID: UUID(), key: nil).url(to: .newApp)))
        #expect(newApp.importState == .failed(message: AppMigrationError.wrongSession.localizedDescription))
        #expect(newApp.handle(url: AppMigrationLink.payloadReady(sessionID: UUID(), key: "short").url(to: .newApp)))
        #expect(newApp.importState == .failed(message: AppMigrationError.wrongSession.localizedDescription))
        #expect(!newApp.handle(url: URL(string: "homeassistant-ohf-dev://settings")!))
        #expect(!newApp.handle(url: AppMigrationLink.request(session).url(to: .previousApp)))

        let completed = UUID()
        AppMigrationSessionStore.saveCompleted(completed)
        newApp.finishImport()
        #expect(newApp.completedSummary == nil)

        #expect(newApp.handle(url: AppMigrationLink.restart(sessionID: completed).url(to: .newApp)))
        #expect(newApp.importState == .openingPreviousApp)

        newApp.handle(url: AppMigrationLink.payloadReady(sessionID: session.id, key: nil).url(to: .newApp))
        #expect(newApp.importState == .failed(message: AppMigrationError.wrongSession.localizedDescription))
        newApp.cancelImport()
    }

    @Test func anEmptyOrUnreadablePayloadFailsTheImport() async throws {
        reset()
        defer { reset() }
        let opener = Opener()
        let newApp = Self.make(role: .newApp, opener: opener)
        newApp.startImport()
        let session = try #require(AppMigrationSessionStore.load())

        AppMigrationPasteboard.clear()
        #expect(newApp.handle(url: AppMigrationLink.payloadReady(sessionID: session.id, key: nil).url(to: .newApp)))
        #expect(newApp.importState == .failed(message: AppMigrationError.noPayload.localizedDescription))

        AppMigrationPasteboard.write(Data("not a sealed payload".utf8))
        #expect(newApp.handle(url: AppMigrationLink.payloadReady(sessionID: session.id, key: nil).url(to: .newApp)))
        #expect(newApp.importState == .receiving)
        await expectEventually {
            if case .failed = newApp.importState {
                return true
            }
            return false
        }
        #expect(AppMigrationPasteboard.take() == nil)
        newApp.cancelImport()
    }

    @Test func startingTheTransferClearsWhatThePreviousAppPresents() {
        reset()
        defer { reset() }
        var dismissals = 0
        let previousApp = Self.make(
            role: .previousApp,
            opener: Opener(),
            dismissedPresentedContent: { dismissals += 1 }
        )
        #expect(previousApp.beginTransferFromThisApp())
        #expect(dismissals == 1)
        #expect(previousApp.exportStartedHere)
        previousApp.declineExport()
        #expect(!previousApp.exportStartedHere)
    }

    @Test func anIdentityThatCannotBeExportedFailsTheTransfer() async {
        reset()
        defer { reset() }
        let previousServers = Current.servers
        let servers = FakeServerManager()
        var secured = ServerInfo.fake()
        secured.connection.clientCertificate = ClientCertificate(
            keychainIdentifier: "missing-identity",
            displayName: "Gone"
        )
        servers.add(identifier: .init(rawValue: UUID().uuidString), serverInfo: secured)
        Current.servers = servers
        defer { Current.servers = previousServers }

        let opener = Opener()
        let previousApp = Self.make(role: .previousApp, opener: opener)
        #expect(previousApp.beginTransferFromThisApp())
        previousApp.transfer()
        await expectEventually {
            if case .failed = previousApp.exportState {
                return true
            }
            return false
        }
        #expect(opener.opened.isEmpty)
        previousApp.declineExport()
    }

    @Test func thePreviousAppTakesOverOnRequestAndHandsBackWhenDeclined() async {
        reset()
        defer { reset() }
        let previousServers = Current.servers
        Current.servers = FakeServerManager(initial: 1)
        defer { Current.servers = previousServers }
        let opener = Opener()
        var released = 0
        let previousApp = Self.make(role: .previousApp, opener: opener, releasedPush: { released += 1 })
        let session = AppMigrationSession.make()

        #expect(previousApp.handle(url: AppMigrationLink.request(session).url(to: .previousApp)))
        #expect(previousApp.exportRequest == session)
        #expect(!previousApp.exportStartedHere)
        #expect(previousApp.handoffPhase == .requested(session, startedHere: false))
        #expect(AppMigrationHandoffStore.isActive)
        #expect(HomeAssistantAPI.connectionsSuspended)
        #expect(previousApp.keepsScreenOn)
        #expect(!previousApp.hasHandedOff)
        #expect(previousApp.exportSummary.serverCount == Current.servers.all.count)
        previousApp.restoreHandoffIfNeeded()
        previousApp.releasePushRegistrationIfHandedOff()
        #expect(released == 0)

        #expect(previousApp.exportState == .idle)

        previousApp.declineExport()
        await expectEventually { opener.links.contains(.declined(sessionID: session.id)) }
        #expect(previousApp.handoffPhase == nil)
        #expect(previousApp.exportRequest == nil)
        #expect(!HomeAssistantAPI.connectionsSuspended)
        #expect(!previousApp.keepsScreenOn)

        previousApp.openNewApp()
        await expectEventually { opener.opened.last == AppMigrationRole.newApp.baseURL }
    }

    @Test func aTransferFailsWhenTheNewAppDoesNotOpen() async {
        reset()
        defer { reset() }
        let opener = Opener()
        opener.answer = { _ in false }
        let previousApp = Self.make(role: .previousApp, opener: opener, canOpen: false, pacing: 0.2)
        #expect(!previousApp.beginTransferFromThisApp())
        #expect(previousApp.handle(url: AppMigrationLink.request(.make()).url(to: .previousApp)))

        previousApp.transfer()
        #expect(previousApp.exportState == .preparing)
        let failed = AppMigrationExportState.failed(message: AppMigrationError.newAppUnavailable.localizedDescription)
        await expectEventually { previousApp.exportState == failed }
        #expect(AppMigrationPasteboard.take() == nil)
        previousApp.declineExport()
    }

    @Test func aSecondFailureInARowOffersTroubleshooting() async {
        reset()
        defer { reset() }
        let opener = Opener()
        opener.answer = { _ in false }
        let previousApp = Self.make(role: .previousApp, opener: opener, canOpen: false)
        let failed = AppMigrationExportState.failed(message: AppMigrationError.newAppUnavailable.localizedDescription)
        let request = AppMigrationLink.request(.make()).url(to: .previousApp)
        #expect(previousApp.handle(url: request))

        previousApp.transfer()
        await expectEventually { previousApp.exportState == failed }
        previousApp.transfer()
        await expectEventually { previousApp.exportState == .failedAgain }
        previousApp.transfer()
        #expect(previousApp.exportState == .preparing)
        await expectEventually { previousApp.exportState == .failedAgain }

        previousApp.declineExport()
        #expect(previousApp.exportState == .idle)
        #expect(previousApp.handle(url: request))
        previousApp.transfer()
        await expectEventually { previousApp.exportState == failed }
        previousApp.declineExport()
    }

    @Test func aRelaunchRestoresThePersistedPhase() {
        reset()
        defer { reset() }
        let session = AppMigrationSession.make()
        var released = 0

        AppMigrationHandoffStore.save(.requested(session, startedHere: true))
        let requested = Self.make(role: .previousApp, opener: Opener(), releasedPush: { released += 1 })
        #expect(requested.exportRequest == session)
        #expect(requested.exportStartedHere)
        #expect(requested.keepsScreenOn)

        AppMigrationHandoffStore.save(.handedOff(sessionID: session.id))
        let handedOff = Self.make(role: .previousApp, opener: Opener(), releasedPush: { released += 1 })
        #expect(handedOff.exportState == .handedOff)
        #expect(handedOff.hasHandedOff)
        #expect(!handedOff.keepsScreenOn)
        handedOff.restoreHandoffIfNeeded()
        #expect(HomeAssistantAPI.connectionsSuspended)
        handedOff.releasePushRegistrationIfHandedOff()
        #expect(released == 1)
    }

    @Test func aConfiguredNewAppAsksBeforeItsSetupIsReplaced() async throws {
        reset()
        defer { reset() }
        let previousServers = Current.servers
        Current.servers = FakeServerManager(initial: 1)
        defer { Current.servers = previousServers }
        let serversService = AppMigrationKeychainStore.servers.service
        for server in Current.servers.all {
            try Self.store(
                JSONEncoder().encode(server.info),
                service: serversService,
                account: server.identifier.rawValue
            )
        }
        defer { Self.wipe(service: serversService) }
        let existingName = try #require(Current.servers.all.first?.info.name)

        let previousOpener = Opener()
        let newOpener = Opener()
        var restored = 0
        let previousApp = Self.make(role: .previousApp, opener: previousOpener, restoredPush: { restored += 1 })
        let newApp = Self.make(role: .newApp, opener: newOpener)
        previousOpener.answer = { url in newApp.handle(url: url) }
        newOpener.answer = { url in previousApp.handle(url: url) }

        #expect(previousApp.beginTransferFromThisApp())
        let request = try #require(previousApp.exportRequest)
        previousApp.transfer()
        await expectEventually { newApp.importState?.isConfirmingReplacement == true }
        #expect(newApp.importState == .confirmingReplacement(
            existingServerNames: [existingName],
            incomingServerNames: [existingName]
        ))
        #expect(previousApp.exportState == .handedOff)
        #expect(Current.servers.all.count == 1)
        #expect(newApp.keepsScreenOn)

        // A stray decline reaches neither side: the previous app only takes it for the session it handed off.
        let strayDecline = AppMigrationLink.declined(sessionID: UUID()).url(to: .previousApp)
        #expect(!previousApp.handle(url: strayDecline))
        #expect(previousApp.handoffPhase == .handedOff(sessionID: request.id))

        newApp.keepExistingSetup()
        await expectEventually { previousApp.handoffPhase == nil }
        #expect(newOpener.links.contains(.declined(sessionID: request.id)))
        #expect(newApp.importState == nil)
        #expect(!newApp.keepsScreenOn)
        #expect(AppMigrationSessionStore.load() == nil)
        #expect(previousApp.exportState == .idle)
        #expect(previousApp.exportRequest == nil)
        #expect(!HomeAssistantAPI.connectionsSuspended)
        #expect(restored == 1)
        #expect(Current.servers.all.count == 1)
        newApp.replaceExistingSetup()
        #expect(newApp.importState == nil)

        #expect(previousApp.beginTransferFromThisApp())
        previousApp.transfer()
        await expectEventually { newApp.importState?.isConfirmingReplacement == true }
        newApp.replaceExistingSetup()
        await expectEventually { newApp.completedSummary != nil }
        #expect(newApp.completedSummary?.serverNames == [existingName])
        #expect(Current.servers.all.count == 1)
        #expect(previousApp.exportState == .handedOff)
        newApp.finishImport()
    }

    @Test func theWholeHandoffRoundTripsIncludingRestart() async throws {
        reset()
        defer { reset() }
        let previousServers = Current.servers
        let certificate = try ClientCertificateManager.shared.importP12(
            data: TestClientCertificateBundle.data,
            password: TestClientCertificateBundle.password,
            identifier: "round-trip"
        )
        let servers = FakeServerManager(initial: 1)
        var secured = ServerInfo.fake()
        secured.connection.clientCertificate = certificate
        servers.add(identifier: .init(rawValue: UUID().uuidString), serverInfo: secured)
        Current.servers = servers
        defer { Current.servers = previousServers }
        let serversService = AppMigrationKeychainStore.servers.service
        for server in Current.servers.all {
            try Self.store(
                JSONEncoder().encode(server.info),
                service: serversService,
                account: server.identifier.rawValue
            )
        }
        defer { Self.wipe(service: serversService) }

        defer { resetStores() }
        let previousVendor = Current.device.identifierForVendor
        let vendorID = "ohf-app-vendor"
        Current.device.identifierForVendor = { vendorID }
        defer { Current.device.identifierForVendor = previousVendor }
        for server in Current.servers.all {
            Current.settingsStore.updateRegistrationRecord(for: server.identifier) { record in
                record.current = RegistrationIdentity(
                    deviceID: "transferred-device",
                    ownerVendorID: "nabu-casa-app-vendor"
                )
            }
        }
        defer {
            for server in Current.servers.all {
                Current.settingsStore.updateRegistrationRecord(for: server.identifier) { $0 = RegistrationRecord() }
            }
        }

        let previousOpener = Opener()
        let newOpener = Opener()
        var released = 0
        let previousApp = Self.make(role: .previousApp, opener: previousOpener, releasedPush: { released += 1 })
        let newApp = Self.make(role: .newApp, opener: newOpener)
        previousOpener.answer = { url in newApp.handle(url: url) }
        newOpener.answer = { url in previousApp.handle(url: url) }

        #expect(previousApp.beginTransferFromThisApp())
        guard let request = previousApp.exportRequest else {
            Issue.record("The previous app did not mint a session")
            return
        }
        #expect(previousApp.handoffPhase == .requested(request, startedHere: true))

        previousApp.transfer()
        // The test process already holds the servers, so the new app asks before replacing them.
        await expectEventually { newApp.importState?.isConfirmingReplacement == true }
        newApp.replaceExistingSetup()
        await expectEventually { newApp.completedSummary != nil }
        #expect(newApp.completedSummary?.serverNames.count == 2)
        for server in Current.servers.all {
            #expect(!RegistrationOwnership().isRegisteredByAnotherDevice(server))
            #expect(Current.settingsStore.currentRegistrationIdentity(for: server).ownerVendorID == vendorID)
        }
        #expect(ClientCertificateManager.shared.hasIdentity(for: certificate))
        assertLightDarkSnapshots(
            of: AppMigrationFlowView(coordinator: newApp, skipAction: {}, finishAction: {}),
            named: "new-00c-flow-success"
        )
        #expect(newApp.importState == nil)
        #expect(newApp.keepsScreenOn)
        #expect(previousApp.exportState == .handedOff)
        #expect(previousApp.hasHandedOff)
        #expect(released == 1)
        #expect(AppMigrationSessionStore.loadCompleted() == request.id)
        #expect(AppMigrationPasteboard.take() == nil)

        previousApp.transferAgain()
        await expectEventually { previousApp.handoffPhase != .handedOff(sessionID: request.id) }
        guard case let .requested(again, startedHere) = previousApp.handoffPhase else {
            Issue.record("The previous app did not take the restart")
            return
        }
        #expect(!startedHere)
        #expect(newApp.importState == .openingPreviousApp)

        previousApp.transfer()
        await expectEventually { newApp.completedSummary != nil && previousApp.exportState == .handedOff }
        #expect(AppMigrationSessionStore.loadCompleted() == again.id)
        newApp.finishImport()
    }
}
