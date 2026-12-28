import Foundation
import HADevicePairing
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing

/// Signing the watch in as a person does it: from the button, through the scanner, to the sheet that lists
/// the servers and says how it went.
@Suite(.sharedState)
@MainActor
final class AppleWatchSignInScreensTests {
    private typealias Strings = L10n.Settings.AppleWatch.SignIn

    /// Holds a sending until the test has looked at the screen.
    private final class Gate {
        private(set) var isWaiting = false
        private var continuation: CheckedContinuation<Void, Never>?

        func wait() async {
            await withCheckedContinuation {
                continuation = $0
                isWaiting = true
            }
        }

        func open() {
            continuation?.resume()
            continuation = nil
        }
    }

    private let offer = WatchPairingReceiver().offer
    private let server = ServerFixture.withRemoteConnection
    private let previousStore = AppleWatchSignInStore.shared
    private let store: AppleWatchSignInStore

    init() throws {
        let defaults = try #require(UserDefaults(suiteName: "AppleWatchSignInScreensTests-\(UUID().uuidString)"))
        self.store = AppleWatchSignInStore(defaults: defaults, isWatchAppInstalled: { true })
    }

    private func say(_ state: WatchSignInState, for servers: [Server]? = nil) {
        let states = (servers ?? [server]).map { ($0.identifier.rawValue, state.rawValue) }
        store.update(from: [WatchContext.signIn.rawValue: Dictionary(uniqueKeysWithValues: states)])
    }

    private func scan(_ code: String, on screen: SwiftUIScreenDriver) async throws {
        func find(in controller: UIViewController?) -> BarcodeScannerHostingController? {
            guard let controller else { return nil }
            return controller as? BarcodeScannerHostingController
                ?? controller.children.lazy.compactMap { find(in: $0) }.first
        }
        var scanner: BarcodeScannerHostingController?
        await screen.waitUntil {
            scanner = find(in: screen.presented)
            return scanner?.rootView.cameraDataModel.delegate != nil
        }
        let camera = try #require(scanner).rootView.cameraDataModel
        // The camera goes on reporting it until the scanner is gone.
        camera.didDetectBarcode(code, format: "qr_code")
        await screen.settle(1)
        camera.didDetectBarcode(code, format: "qr_code")
    }

    private func waitForLabel(_ label: String, on screen: SwiftUIScreenDriver) async -> Bool {
        for _ in 0 ..< 300 {
            let labels = await screen.accessibilityLabels()
            if labels.contains(label) { return true }
            await screen.settle()
        }
        return false
    }

    private func scanButton() async -> SwiftUIScreenDriver {
        await SwiftUIScreenDriver.show(ScanButton())
    }

    private struct ScanButton: View {
        var onDone: (() -> Void)?
        @State private var isScanning = false

        var body: some View {
            List {
                Button("Scan") { isScanning = true }
                    .appleWatchSignInFlow(
                        isScanning: $isScanning,
                        prepareCamera: { $0.authorizationStatus = { .denied } },
                        onDone: onDone
                    )
            }
        }
    }

    @Test func aScannedCodeAsksWhichServerToSignInTo() async throws {
        Current.servers = FakeServerManager(initial: 1)
        let screen = await scanButton()
        defer { screen.close() }
        await screen.tapRow(IndexPath(item: 0, section: 0))
        try await scan(#require(offer.url).absoluteString, on: screen)
        let isAsked = await waitForLabel(Strings.title, on: screen)
        #expect(isAsked)
    }

    /// Whichever way it goes, down with a swipe included, the announcement under it goes too.
    @Test func whatIsUnderTheSheetHearsThatItIsGone() async throws {
        Current.servers = FakeServerManager(initial: 1)
        var isDone = false
        let screen = await SwiftUIScreenDriver.show(ScanButton { isDone = true })
        defer { screen.close() }
        await screen.tapRow(IndexPath(item: 0, section: 0))
        try await scan(#require(offer.url).absoluteString, on: screen)
        let isAsked = await waitForLabel(Strings.title, on: screen)
        #expect(isAsked)
        #expect(!isDone)
        screen.presented?.dismiss(animated: false)
        await screen.waitUntil { isDone }
        #expect(isDone)
    }

    @Test(arguments: [L10n.doneLabel, L10n.closeLabel])
    func theSheetCanBeClosed(button: String) async throws {
        let model = AppleWatchSignInModel(offer: offer, store: store, askWatch: { [server] in
            [WatchContext.signIn.rawValue: [server.identifier.rawValue: "own"]]
        })
        let (server, store) = (server, store)
        let screen = await SwiftUIScreenDriver.show(Color.clear.sheet(isPresented: .constant(true)) {
            AppleWatchSignInView(model: model, servers: [server], store: store)
        }, inNavigationStack: false)
        defer { screen.close() }
        let isComplete = await waitForLabel(Strings.Complete.title, on: screen)
        #expect(isComplete)
        let isTapped = await screen.tapButton(titled: button, in: screen.presented?.view)
        #expect(isTapped)
    }

    /// What the phone last heard may be of a watch that was replaced since.
    @Test(arguments: [true, false])
    func aWatchThatSaysOtherwiseCanBeSignedIn(answers: Bool) async throws {
        say(.own)
        let asking = Gate()
        let model = AppleWatchSignInModel(offer: offer, store: store, askWatch: { [server] in
            await asking.wait()
            return answers ? [WatchContext.signIn.rawValue: [server.identifier.rawValue: "signed_out"]] : nil
        })
        let screen = await SwiftUIScreenDriver.show(
            AppleWatchSignInView(model: model, servers: [server], store: store),
            inNavigationStack: false
        )
        defer { screen.close() }
        await screen.waitUntil { asking.isWaiting }
        let button = "\(Strings.button), \(server.info.name)"
        let before = await screen.accessibilityLabels()
        #expect(!before.contains(button))
        asking.open()
        let canSignIn = await waitForLabel(button, on: screen)
        #expect(canSignIn)
    }

    /// The way the app waits for the login and reaches the watch, neither of which comes to anything here.
    @Test func aLoginThatIsClosedAndAWatchThatIsAway() async throws {
        let waiting = AppleWatchSignInModel(offer: offer, store: store)
        let signIn = Task { await waiting.signIn(to: server) }
        while waiting.login == nil {
            await Task.yield()
        }
        waiting.login?.onCompletion?(.failure(CancellationError()))
        await signIn.value
        #expect(waiting.failure == nil)

        let start = Date()
        Current.date = { start }
        let sending = AppleWatchSignInModel(offer: offer, store: store, waitForLogin: { _ in "code" }, pause: {
            Current.date = { start.addingTimeInterval(60) }
        })
        await sending.signIn(to: server)
        #expect(sending.failure?.error == .unreachable)
    }

    @Test func aCodeThatIsNotAWatchsIsSaid() async throws {
        let screen = await scanButton()
        defer { screen.close() }
        await screen.tapRow(IndexPath(item: 0, section: 0))
        try await scan("https://example.com", on: screen)
        await screen.waitUntil { screen.alert != nil }
        #expect(screen.alert?.message == AppleWatchSignInError.invalidCode.localizedDescription)
        await screen.tapAlertButton(L10n.okLabel)
        await screen.waitUntil { screen.alert == nil }
        #expect(screen.alert == nil)
    }

    @Test func theSheetFollowsTheSignIn() async throws {
        let sending = Gate()
        let model = AppleWatchSignInModel(offer: offer, store: store, waitForLogin: { _ in "code" }, send: { _, _ in
            await sending.wait()
            return .signedIn
        })
        let screen = await SwiftUIScreenDriver.show(
            AppleWatchSignInView(model: model, servers: [server], store: store),
            inNavigationStack: false
        )
        defer { screen.close() }

        let isTapped = await screen.tapButton(titled: "\(Strings.button), \(server.info.name)")
        #expect(isTapped)
        await screen.waitUntil { sending.isWaiting }
        #expect(model.current == server)
        sending.open()
        let isComplete = await waitForLabel(Strings.Complete.title, on: screen)
        #expect(isComplete)
    }

    /// A wrist that is down is asked for, and the person need not wait for it.
    @Test func theWaitForTheWatchCanBeClosed() async throws {
        let pausing = Gate()
        var isCancelled = false
        let model = AppleWatchSignInModel(offer: offer, store: store, waitForLogin: { _ in "code" }, send: { _, _ in
            throw AppleWatchSignInError.unreachable
        }, pause: {
            await pausing.wait()
            isCancelled = Task.isCancelled
            try Task.checkCancellation()
        })
        let screen = await SwiftUIScreenDriver.show(
            AppleWatchSignInView(model: model, servers: [server], store: store),
            inNavigationStack: false
        )
        defer { screen.close() }

        let isTapped = await screen.tapButton(titled: "\(Strings.button), \(server.info.name)")
        #expect(isTapped)
        let isAsked = await waitForLabel(Strings.Sending.title, on: screen)
        #expect(isAsked)
        await screen.waitUntil { pausing.isWaiting }
        await screen.tapBarButton()
        pausing.open()
        await screen.waitUntil { model.current == nil }
        #expect(isCancelled)
        #expect(model.failure == nil)
    }

    @Test func theLoginPageComesUp() async throws {
        let login = Gate()
        let model = AppleWatchSignInModel(offer: offer, store: store, waitForLogin: { _ in
            await login.wait()
            return "code"
        }, send: { _, _ in .signedIn })
        let screen = await SwiftUIScreenDriver.show(
            AppleWatchSignInView(model: model, servers: [server], store: store),
            inNavigationStack: false
        )
        defer { screen.close() }
        let signIn = Task { await model.signIn(to: server) }
        // Another one while it is at it changes nothing.
        await screen.waitUntil { login.isWaiting && screen.presented != nil }
        #expect(screen.presented != nil)
        await model.signIn(to: ServerFixture.standard)
        #expect(model.current == server)
        login.open()
        await signIn.value
        #expect(model.current == nil)
    }

    @Test func aFailureIsSaidAndCanBeTriedAgain() async throws {
        var replies: [PairingReply] = [.refused, .refused, .signedIn]
        let model = AppleWatchSignInModel(offer: offer, store: store, waitForLogin: { _ in "code" }, send: { _, _ in
            replies.removeFirst()
        })
        let screen = await SwiftUIScreenDriver.show(
            AppleWatchSignInView(model: model, servers: [server], store: store),
            inNavigationStack: false
        )
        defer { screen.close() }

        await model.signIn(to: server)
        await screen.waitUntil { screen.alert != nil }
        #expect(screen.alert?.message == AppleWatchSignInError.refused.localizedDescription)
        await screen.tapAlertButton(L10n.cancelLabel)
        await screen.waitUntil { model.failure == nil && screen.alert == nil }
        #expect(replies.count == 2)

        await model.signIn(to: server)
        await screen.waitUntil { screen.alert != nil }
        await screen.tapAlertButton(L10n.Watch.Sync.retry)
        await screen.waitUntil { self.store.state(of: self.server) == .own }
        #expect(store.state(of: server) == .own)
        #expect(replies.isEmpty)
    }

    @Test func theAnnouncementCanBePutOff() async throws {
        let screen = await SwiftUIScreenDriver.show(
            Color.clear.sheet(isPresented: .constant(true)) { AppleWatchSignInAnnouncementView() },
            inNavigationStack: false
        )
        defer { screen.close() }
        let isShown = await waitForLabel(Strings.Announcement.title, on: screen)
        #expect(isShown)
        let isTapped = await screen.tapButton(titled: Strings.later)
        #expect(isTapped)
    }

    @Test func theSettingsBadgeCountsWhatIsLeft() async throws {
        AppleWatchSignInStore.shared = store
        defer { AppleWatchSignInStore.shared = previousStore }
        let servers = FakeServerManager(initial: 2)
        Current.servers = servers
        say(.iPhone, for: servers.all)
        let screen = await SwiftUIScreenDriver.show(
            SettingsView(recentAlerts: RecentServerAlertsObserver(fetch: { [] })).injectingViewControllerProvider(),
            size: CGSize(width: 390, height: 4000),
            inNavigationStack: false
        )
        defer { screen.close() }
        let labels = await screen.accessibilityLabels()
        let isWatchListed = SettingsItem.watch.isVisible
        #expect(labels.contains { $0.contains(Strings.needed) } == isWatchListed)
    }

    /// What the launch messages show, over the frontend.
    @Test(arguments: [true, false])
    func theAppAsksOnceItIsOpened(wasScannedBefore: Bool) async throws {
        AppleWatchSignInStore.shared = store
        let didEvaluate = LaunchMessagesState.didEvaluate
        defer {
            AppleWatchSignInStore.shared = previousStore
            LaunchMessagesState.didEvaluate = didEvaluate
        }
        let servers = FakeServerManager(initial: 0)
        let server = servers.addFake()
        server.info.connection.set(address: URL(string: "http://127.0.0.1:9"), for: .external)
        Current.servers = servers
        say(.iPhone, for: [server])
        if wasScannedBefore {
            store.pendingOffer = offer
        }
        LaunchMessagesState.didEvaluate = false

        let screen = await SwiftUIScreenDriver.show(
            HomeAssistantView(server: server, onWebViewController: { _ in }),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer { screen.close() }
        if wasScannedBefore {
            await screen.waitUntil(timeout: 30) { self.store.pendingOffer == nil }
            #expect(store.pendingOffer == nil)
        } else {
            await screen.waitUntil(timeout: 30) { !self.store.isAnnouncementDue(servers: [server]) }
            #expect(!store.isAnnouncementDue(servers: [server]))
        }
        #expect(screen.presented != nil)
    }
}
