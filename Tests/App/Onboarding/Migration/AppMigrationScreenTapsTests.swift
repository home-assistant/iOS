import Foundation
@testable import HomeAssistant
import PromiseKit
@testable import Shared
import SharedTesting
import SwiftUI
import Testing

/// Every button of the transfer screens, pressed on the screen that shows it.
///
/// `.sharedState`: the tests swap `Current.focusStatus`' answers, `Current.backgroundTask`, `Current.servers`,
/// the role this build plays and the persisted handoff.
@Suite(.sharedState)
@MainActor
struct AppMigrationScreenTapsTests {
    private final class Taps {
        var names: [String] = []
        var opened: [URL] = []

        func action(_ name: String) -> () -> Void {
            { self.names.append(name) }
        }
    }

    private final class NoTimeBackgroundTasks: HomeAssistantBackgroundTaskRunner {
        func callAsFunction<PromiseValue>(
            withName name: String,
            requiringAssertion: Bool,
            wrapping: (TimeInterval?) -> Promise<PromiseValue>
        ) -> Promise<PromiseValue> {
            Promise(error: BackgroundTaskError.outOfTime)
        }
    }

    private final class Phase: ObservableObject {
        @Published var value: ScenePhase = .inactive
    }

    private struct PhaseHost<Content: View>: View {
        @ObservedObject var phase: Phase
        let content: Content

        var body: some View {
            content.environment(\.scenePhase, phase.value)
        }
    }

    private static let screenSize = CGSize(width: 390, height: 1400)

    private func coordinator(role: AppMigrationRole, canOpen: Bool, taps: Taps = Taps()) -> AppMigrationCoordinator {
        var dependencies = AppMigrationCoordinatorDependencies()
        dependencies.role = role
        dependencies.canOpen = { _ in canOpen }
        dependencies.open = { url in
            taps.opened.append(url)
            return true
        }
        dependencies.pacing = 0
        dependencies.adoptPushRegistration = {}
        dependencies.releasePushRegistration = {}
        dependencies.restorePushRegistration = {}
        dependencies.refreshLocalPushManagers = {}
        dependencies.dismissPresentedContent = {}
        return AppMigrationCoordinator(dependencies: dependencies)
    }

    private func withScreen(_ view: some View, _ body: (SwiftUIScreenDriver) async throws -> Void) async throws {
        let driver = await SwiftUIScreenDriver.show(view, size: Self.screenSize)
        defer {
            driver.host.dismiss(animated: false)
            driver.close()
        }
        try await body(driver)
    }

    private func withFocusPermission(
        _ initial: FocusStatusWrapper.AuthorizationStatus,
        answering answer: FocusStatusWrapper.AuthorizationStatus = .denied,
        _ body: () async throws -> Void
    ) async rethrows {
        let focus = Current.focusStatus
        let previousAvailable = focus.isAvailable
        let previousStatus = focus.authorizationStatus
        let previousRequest = focus.requestAuthorization
        let previousRunner = Current.backgroundTask
        defer {
            focus.isAvailable = previousAvailable
            focus.authorizationStatus = previousStatus
            focus.requestAuthorization = previousRequest
            Current.backgroundTask = previousRunner
        }
        var status = initial
        focus.isAvailable = { true }
        focus.authorizationStatus = { status }
        focus.requestAuthorization = {
            status = answer
            return .value(answer)
        }
        Current.backgroundTask = NoTimeBackgroundTasks()
        try await body()
    }

    // MARK: - Import

    @Test func askingThePreviousAppAgainOpensIt() async throws {
        let taps = Taps()
        try await withScreen(importView(.openingPreviousApp, taps: taps)) { driver in
            await #expect(driver.tapButton(titled: L10n.AppMigration.Import.OpenCheck.retryButton))
            #expect(taps.names == ["open"])
        }
    }

    @Test func theReplacementQuestionPassesOnEitherAnswer() async throws {
        let taps = Taps()
        let state = AppMigrationImportState.confirmingReplacement(
            existingServerNames: ["Home"],
            incomingServerNames: ["Cabin"]
        )
        try await withScreen(importView(state, taps: taps)) { driver in
            await #expect(driver.tapButton(titled: L10n.AppMigration.Import.Replace.transferButton))
            await #expect(driver.tapButton(titled: L10n.AppMigration.Import.Replace.keepButton))
            #expect(taps.names == ["replace", "keep"])
        }
    }

    // MARK: - Export

    @Test func aFailedExportCanBeRetriedOrLeftForLater() async throws {
        let taps = Taps()
        try await withScreen(exportView(.failed(message: "It failed"), taps: taps)) { driver in
            await #expect(driver.tapButton(titled: L10n.AppMigration.Export.Failed.retryButton))
            await #expect(driver.tapButton(titled: L10n.AppMigration.Export.laterButton))
            #expect(taps.names == ["transfer", "cancel"])
        }
    }

    @Test func aRepeatedFailureCanBeRetriedOrLeftForLater() async throws {
        let taps = Taps()
        try await withScreen(exportView(.failedAgain, taps: taps)) { driver in
            await #expect(driver.tapButton(titled: L10n.AppMigration.Export.Failed.retryButton))
            await #expect(driver.tapButton(titled: L10n.AppMigration.Export.laterButton))
            #expect(taps.names == ["transfer", "cancel"])
        }
    }

    @Test func transferringAgainAsksFirst() async throws {
        let taps = Taps()
        try await withScreen(exportView(.handedOff, taps: taps)) { driver in
            await #expect(driver.tapButton(titled: L10n.AppMigration.Export.HandedOff.transferAgainButton))
            await #expect(driver.waitUntil { driver.alert != nil })
            #expect(taps.names.isEmpty)

            await driver.tapAlertButton(L10n.AppMigration.Export.TransferAgainConfirmation.confirmButton)
            #expect(taps.names == ["again"])
        }
    }

    @Test func transferringExplainsThePasteFirst() async throws {
        let taps = Taps()
        try await withScreen(exportView(.idle, taps: taps)) { driver in
            await #expect(driver.tapButton(titled: L10n.AppMigration.Export.laterButton))
            #expect(taps.names == ["cancel"])

            await #expect(driver.tapButton(titled: L10n.AppMigration.Export.transferButton))
            await #expect(driver.waitUntil { driver.alert != nil })
            #expect(taps.names == ["cancel"])

            await driver.tapAlertButton(L10n.AppMigration.Overview.PasteNotice.continueButton)
            #expect(taps.names == ["cancel", "transfer"])
        }
    }

    // MARK: - Flow

    @Test func theFlowStartsTheTransferAndCanBeCancelled() async throws {
        AppMigrationSessionStore.clear()
        defer { AppMigrationSessionStore.clear() }
        let taps = Taps()
        let coordinator = coordinator(role: .newApp, canOpen: true, taps: taps)
        let flow = AppMigrationFlowView(
            coordinator: coordinator,
            skipAction: taps.action("skip"),
            finishAction: taps.action("finish")
        )
        try await withScreen(flow) { driver in
            await #expect(driver.tapButton(titled: L10n.AppMigration.Overview.startButton))
            await #expect(driver.waitUntil { driver.alert != nil })
            #expect(coordinator.importState == nil)

            await driver.tapAlertButton(L10n.AppMigration.Overview.PasteNotice.continueButton)
            #expect(coordinator.importState == .openingPreviousApp)
            await #expect(driver.waitUntil { taps.opened.count == 1 })

            await #expect(driver.tapButton(titled: L10n.AppMigration.Import.cancelButton))
            #expect(coordinator.importState == nil)
            #expect(taps.names == ["skip"])
        }
    }

    @Test func skippingThePermissionsFinishesTheFlow() async throws {
        try await withFocusPermission(.notDetermined) {
            let taps = Taps()
            let flow = AppMigrationFlowView(
                coordinator: coordinator(role: .newApp, canOpen: true),
                permissionsToAllow: [.focus],
                skipAction: taps.action("skip"),
                finishAction: taps.action("finish")
            )
            try await withScreen(flow) { driver in
                await #expect(driver.tapButton(titled: L10n.AppMigration.Permissions.skipButton))
                #expect(taps.names == ["finish"])
            }
        }
    }

    // MARK: - Permissions

    @Test func allowingEverythingAsksAndThenContinues() async throws {
        try await withFocusPermission(.notDetermined, answering: .authorized) {
            let taps = Taps()
            let view = AppMigrationPermissionsView(permissions: [.focus], continueAction: taps.action("continue"))
            try await withScreen(view) { driver in
                await #expect(driver.tapButton(titled: L10n.AppMigration.Permissions.allowAllButton))
                #expect(taps.names.isEmpty)
                #expect(Current.focusStatus.authorizationStatus() == .authorized)

                let settled = await waitForLabel(L10n.AppMigration.Permissions.continueButton, in: driver)
                #expect(settled)
                await #expect(driver.tapButton(titled: L10n.AppMigration.Permissions.continueButton))
                #expect(taps.names == ["continue"])
            }
        }
    }

    @Test func aPermissionRowAsksOnceAndThenOpensSettings() async throws {
        try await withFocusPermission(.notDetermined, answering: .denied) {
            let view = AppMigrationPermissionsView(permissions: [.focus], continueAction: {})
            try await RecordingURLOpener.with { opener in
                try await withScreen(view) { driver in
                    try await tapRow(of: .focus, in: driver)
                    #expect(Current.focusStatus.authorizationStatus() == .denied)
                    #expect(opener.openSettingsDestination == nil)

                    let settled = await waitForLabel(L10n.AppMigration.Permissions.continueButton, in: driver)
                    #expect(settled)
                    try await tapRow(of: .focus, in: driver)
                    #expect(opener.openSettingsDestination == SensorPermission.focus.settingsDestination)
                }
            }
        }
    }

    @Test func comingBackReadsThePermissionsAgain() async throws {
        try await withFocusPermission(.notDetermined) {
            let phase = Phase()
            let view = PhaseHost(
                phase: phase,
                content: AppMigrationPermissionsView(permissions: [.focus], continueAction: {})
            )
            try await withScreen(view) { driver in
                Current.focusStatus.authorizationStatus = { .authorized }
                await #expect(!driver.accessibilityLabels().contains(L10n.AppMigration.Permissions.continueButton))

                phase.value = .active
                let settled = await waitForLabel(L10n.AppMigration.Permissions.continueButton, in: driver)
                #expect(settled)
            }
        }
    }

    // MARK: - Getting the new app

    @Test func theStoreStepReportsAMissingAppAndTakesOverOnceItIsThere() async throws {
        AppMigrationHandoffStore.save(nil)
        defer { AppMigrationHandoffStore.save(nil) }
        let taps = Taps()
        let missing = AppMigrationGetNewAppView(
            coordinator: coordinator(role: .previousApp, canOpen: false),
            backAction: taps.action("back"),
            transferStartedAction: taps.action("started")
        )
        try await withScreen(missing) { driver in
            await #expect(driver.tapButton(titled: L10n.AppMigration.GetNewApp.installedButton))
            let reported = await waitForLabel(L10n.AppMigration.GetNewApp.NotFound.title, in: driver)
            #expect(reported)
            #expect(taps.names.isEmpty)
        }

        let phase = Phase()
        let installed = coordinator(role: .previousApp, canOpen: true)
        defer { installed.declineExport() }
        let returning = PhaseHost(phase: phase, content: AppMigrationGetNewAppView(
            coordinator: installed,
            backAction: taps.action("back"),
            transferStartedAction: taps.action("started")
        ))
        try await withScreen(returning) { driver in
            #expect(taps.names.isEmpty)
            phase.value = .active
            await #expect(driver.waitUntil { taps.names == ["started"] })
            #expect(installed.exportRequest != nil)
        }
    }

    @Test func theStoreStepGoesBackToTheAnnouncement() async throws {
        let view = AppMigrationAnnouncementView(
            coordinator: coordinator(role: .previousApp, canOpen: false),
            showsGetNewApp: true,
            onViewed: {}
        )
        try await withScreen(view) { driver in
            await #expect(driver.tapButton(titled: L10n.AppMigration.GetNewApp.backButton))
            let returned = await waitForLabel(L10n.AppMigration.Announcement.transferButton, in: driver)
            #expect(returned)
        }
    }

    // MARK: - Where the transfer is offered

    @Test func settingsOpensTheAnnouncement() async throws {
        let settings = PrivateSettingsStore()
        let previousServers = Current.servers
        AppMigrationRole.override = .previousApp
        AppMigrationHandoffStore.save(nil)
        defer {
            AppMigrationRole.override = nil
            Current.servers = previousServers
            settings.restore()
        }
        Current.servers = FakeServerManager(initial: 1)

        let driver = await SwiftUIScreenDriver.show(
            SettingsView(recentAlerts: RecentServerAlertsObserver(fetch: { [] })).injectingViewControllerProvider(),
            size: CGSize(width: 390, height: 6000),
            inNavigationStack: false
        )
        defer {
            driver.host.dismiss(animated: false)
            driver.close()
        }
        await #expect(driver.tapButton(titled: L10n.Settings.TransferToNewApp.title))
        await #expect(driver.waitUntil { driver.presented != nil })
        await #expect(driver.waitUntil { !AppMigrationAnnouncement.shouldPresentAtLaunch })
    }

    @Test func theAnnouncementIsTheFirstLaunchMessageUntilItWasSeen() {
        let settings = PrivateSettingsStore()
        let previousServers = Current.servers
        AppMigrationRole.override = .previousApp
        AppMigrationHandoffStore.save(nil)
        defer {
            AppMigrationRole.override = nil
            Current.servers = previousServers
            settings.restore()
        }
        Current.servers = FakeServerManager()

        #expect(LaunchMessagesState.messagesToShow().first?.id == "appMigration")
        AppMigrationAnnouncement.markSeen()
        #expect(!LaunchMessagesState.messagesToShow().map(\.id).contains("appMigration"))
    }

    @Test(arguments: [true, false])
    func onboardingShowsATransferInProgressAndReturnsToItsStart(alreadyRunning: Bool) async throws {
        let shared = AppMigrationCoordinator.shared
        shared.finishImport()
        let previousServers = Current.servers
        let previousBonjour = Current.bonjour
        defer {
            shared.finishImport()
            Current.servers = previousServers
            Current.bonjour = previousBonjour
        }
        Current.servers = FakeServerManager()
        Current.bonjour = { MockBonjour() }
        let session = AppMigrationSession.make()
        AppMigrationSessionStore.save(session)
        let declined = AppMigrationLink.declined(sessionID: session.id).url(to: .newApp)
        if alreadyRunning {
            #expect(shared.handle(url: declined))
        }

        let driver = await SwiftUIScreenDriver.show(
            OnboardingNavigationView(onboardingStyle: .initial),
            size: Self.screenSize,
            inNavigationStack: false
        )
        defer {
            driver.host.dismiss(animated: false)
            driver.close()
        }
        if !alreadyRunning {
            #expect(driver.depth == 1)
            #expect(shared.handle(url: declined))
        }
        await #expect(driver.waitUntil { driver.depth == 2 })

        await #expect(driver.tapButton(titled: L10n.AppMigration.Import.Failed.manualButton))
        await #expect(driver.waitUntil { driver.alert != nil })
        await driver.tapAlertButton(L10n.AppMigration.Import.Failed.ManualConfirmation.confirmButton)
        await #expect(driver.waitUntil { driver.depth == 1 })
        #expect(shared.importState == nil)
    }

    // MARK: - Helpers

    private func waitForLabel(_ label: String, in driver: SwiftUIScreenDriver) async -> Bool {
        for _ in 0 ..< 100 {
            if await driver.accessibilityLabels().contains(label) { return true }
        }
        return false
    }

    private func tapRow(of permission: SensorPermission, in driver: SwiftUIScreenDriver) async throws {
        let labels = await driver.accessibilityLabels()
        let row = try #require(labels.first { $0.contains(permission.title) }, "\(labels)")
        await #expect(driver.tapButton(titled: row))
    }

    private func importView(_ state: AppMigrationImportState, taps: Taps) -> AppMigrationImportView {
        AppMigrationImportView(
            state: state,
            openPreviousAppAction: taps.action("open"),
            retryAction: taps.action("retry"),
            replaceAction: taps.action("replace"),
            keepAction: taps.action("keep"),
            cancelAction: taps.action("cancel")
        )
    }

    private func exportView(_ state: AppMigrationExportState, taps: Taps) -> AppMigrationExportView {
        AppMigrationExportView(
            state: state,
            summary: .preview,
            transferAction: taps.action("transfer"),
            openNewAppAction: taps.action("openNewApp"),
            transferAgainAction: taps.action("again"),
            cancelAction: taps.action("cancel")
        )
    }
}
