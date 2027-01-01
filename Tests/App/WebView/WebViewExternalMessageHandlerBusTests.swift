import CoreBluetooth
import GRDB
@testable import HomeAssistant
import Improv_iOS
import PromiseKit
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// External bus messages the frontend sends that the older XCTest suite leaves out: malformed
/// messages, haptics, connection status, NFC tags, toasts, "Add to" actions and Improv, each
/// checked through what the handler asks the web view to do or answers back over the bus.
@Suite(.sharedState)
@MainActor
struct WebViewExternalMessageHandlerBusTests {
    private final class StubTagManager: TagManager {
        var readResult: Promise<String> = .value("tag-id")
        var writeResult: Promise<String>?
        private(set) var writtenValues: [String] = []

        var isNFCAvailable: Bool { true }
        func readNFC() -> Promise<String> { readResult }
        func writeNFC(value: String) -> Promise<String> {
            writtenValues.append(value)
            return writeResult ?? .value(value)
        }

        var writeDeeplinkResult: Promise<Void> = .value(())
        private(set) var writtenDeeplinks: [URL] = []
        func writeNFC(deeplink: URL, alertMessage: String) -> Promise<Void> {
            writtenDeeplinks.append(deeplink)
            return writeDeeplinkResult
        }

        func handle(userActivity: NSUserActivity) -> TagManagerHandleResult { .unhandled }
        func fireEvent(tag: String) -> Promise<Void> { .value(()) }
    }

    private enum TestError: Error {
        case failed
    }

    private struct Context {
        let handler: WebViewExternalMessageHandler
        let webViewController: MockWebViewController
        let tags: StubTagManager
    }

    private func withHandler(
        improvManager: any ImprovManagerProtocol = ImprovManager.shared,
        _ body: (Context) async throws -> Void
    ) async throws {
        let previousTags = Current.tags
        let previousDatabase = Current.database
        defer {
            Current.tags = previousTags
            Current.database = previousDatabase
        }
        let tags = StubTagManager()
        Current.tags = tags
        let database = try DatabaseQueue()
        for table in DatabaseQueue.tables() {
            try table.createIfNeeded(database: database)
        }
        Current.database = { database }

        let webViewController = MockWebViewController()
        let handler = WebViewExternalMessageHandler(improvManager: improvManager)
        handler.webViewController = webViewController
        try await body(Context(handler: handler, webViewController: webViewController, tags: tags))
        withExtendedLifetime(webViewController) {}
    }

    private func message(_ type: String, id: Int = 7, payload: [String: Any]? = nil) -> [String: Any] {
        var dictionary: [String: Any] = ["type": type, "id": id]
        if let payload {
            dictionary["payload"] = payload
        }
        return dictionary
    }

    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(10)
        while !condition(), Date() < deadline {
            try? await Task.sleep(for: .milliseconds(10))
        }
        return condition()
    }

    /// The JSON the handler last sent over the bus, decoded from the `window.externalBus(...)` call.
    private func lastBusMessage(_ webViewController: MockWebViewController) -> [String: Any]? {
        guard let script = webViewController.lastEvaluatedJavaScriptScript,
              script.hasPrefix("window.externalBus("), script.hasSuffix(")") else { return nil }
        let json = script.dropFirst("window.externalBus(".count).dropLast()
        return (try? JSONSerialization.jsonObject(with: Data(json.utf8))) as? [String: Any]
    }

    private func lastResult(_ webViewController: MockWebViewController) async -> [String: Any]? {
        _ = await waitUntil { lastBusMessage(webViewController)?["type"] as? String == "result" }
        return lastBusMessage(webViewController)?["result"] as? [String: Any]
    }

    // MARK: - Malformed messages

    @Test func messagesAreIgnoredWithoutAWebViewOrAType() async throws {
        try await withHandler { context in
            let orphan = WebViewExternalMessageHandler(improvManager: ImprovManager.shared)
            orphan.handleExternalMessage(message("config_screen/show"))

            context.handler.handleExternalMessage(["id": 1])
            context.handler.handleExternalMessage(message("not/a/real/message"))

            #expect(!context.webViewController.showSettingsCalled)
            #expect(context.webViewController.evaluateJavaScriptCallCount == 0)
        }
    }

    @Test(arguments: [
        "haptic",
        "connection-status",
        "focus_element",
        "toast/show",
        "toast/hide",
        "entity/add_to/get_actions",
        "entity/add_to",
        "camera/show",
    ])
    func aMessageMissingItsPayloadIsIgnored(type: String) async throws {
        try await withHandler { context in
            context.handler.handleExternalMessage(message(type, payload: [:]))

            #expect(!context.webViewController.updateSettingsButtonCalled)
            #expect(!context.webViewController.presentOverlayControllerCalled)
            #expect(context.webViewController.evaluateJavaScriptCallCount == 0)
        }
    }

    // MARK: - Haptics and connection state

    @Test(arguments: ["success", "error", "failure", "warning", "light", "medium", "heavy", "selection", "unknown"])
    func everyHapticTypeIsAccepted(hapticType: String) async throws {
        try await withHandler { context in
            context.handler.handleExternalMessage(message("haptic", payload: ["hapticType": hapticType]))
            #expect(context.webViewController.evaluateJavaScriptCallCount == 0)
        }
    }

    @Test func connectionStatusIsHandedToTheWebView() async throws {
        try await withHandler { context in
            context.handler.handleExternalMessage(message("connection-status", payload: ["event": "auth-invalid"]))
            #expect(context.webViewController.lastSettingButtonState == "auth-invalid")
        }
    }

    // MARK: - NFC tags

    @Test(arguments: [false, true])
    func readingATagAnswersWithItsIdentifier(fails: Bool) async throws {
        try await withHandler { context in
            if fails {
                context.tags.readResult = .init(error: TestError.failed)
            }
            context.handler.handleExternalMessage(message("tag/read", id: 11))

            let result = await lastResult(context.webViewController)
            #expect(result?["success"] as? Bool == !fails)
            #expect(result?["tag"] as? String == (fails ? nil : "tag-id"))
            #expect(lastBusMessage(context.webViewController)?["id"] as? Int == 11)
        }
    }

    @Test(arguments: [
        (tag: "front-door", fails: false, success: true),
        (tag: "front-door", fails: true, success: false),
        (tag: "", fails: false, success: false),
    ])
    func writingATagAnswersWhetherItWorked(tag: String, fails: Bool, success: Bool) async throws {
        try await withHandler { context in
            if fails {
                context.tags.writeResult = .init(error: TestError.failed)
            }
            context.handler.handleExternalMessage(message("tag/write", payload: ["tag": tag, "name": "Door"]))

            let result = await lastResult(context.webViewController)
            #expect(result?["success"] as? Bool == success)
            #expect(context.tags.writtenValues == (tag.isEmpty ? [] : [tag]))
        }
    }

    // MARK: - Toasts

    @Test func toastsAreShownAndHiddenByIdentifier() async throws {
        try await withHandler { context in
            context.handler.handleExternalMessage(message("toast/show", payload: [
                "id": "bus-test-toast",
                "message": "Saved",
                "duration": 30.0,
            ]))
            if #available(iOS 18, *) {
                #expect(ToastPresenter.shared.toast?.id == "bus-test-toast")
            }

            context.handler.handleExternalMessage(message("toast/hide", payload: ["id": "bus-test-toast"]))
            if #available(iOS 18, *) {
                #expect(ToastPresenter.shared.toast?.id != "bus-test-toast")
            }
        }
    }

    // MARK: - Add to

    @Test func addToActionsAreListedForAnEntity() async throws {
        try await withHandler { context in
            context.handler.handleExternalMessage(message(
                "entity/add_to/get_actions",
                id: 21,
                payload: ["entity_id": "light.kitchen"]
            ))

            let result = await lastResult(context.webViewController)
            let actions = try #require(result?["actions"] as? [[String: Any]])
            #expect(actions.contains { $0["name"] as? String == L10n.WebView.AddTo.Option.Widget.title })
            #expect(actions.allSatisfy { $0["app_payload"] is String })
        }
    }

    @Test func anAddToActionFromTheFrontendIsRun() async throws {
        try await withHandler { context in
            let payload = try ExternalEntityAddToAction.from(action: CustomWidgetAction()).appPayload
            context.handler.handleExternalMessage(message(
                "entity/add_to",
                payload: ["entity_id": "light.kitchen", "app_payload": payload]
            ))

            let expectation1 = await waitUntil { context.webViewController.presentOverlayControllerCalled }
            #expect(expectation1)
        }
    }

    @Test func anAddToActionThatCannotBeDecodedIsDropped() async throws {
        try await withHandler { context in
            context.handler.handleExternalMessage(message(
                "entity/add_to",
                payload: ["entity_id": "light.kitchen", "app_payload": "not a payload"]
            ))
            #expect(!context.webViewController.presentOverlayControllerCalled)
        }
    }

    // MARK: - Improv

    @Test func configuringAnImprovDevicePresentsTheImprovSheet() async throws {
        try await withHandler { context in
            context.handler.handleExternalMessage(message("improv/configure_device", payload: ["name": "Sensor"]))

            #expect(context.webViewController.presentOverlayControllerCalled)
            #expect(context.webViewController.overlayedController?.modalPresentationStyle == .overFullScreen)
            context.handler.stopImprovScanIfNeeded()
        }
    }

    @Test func improvDelegateCallbacksAreHarmlessWithoutDevices() async throws {
        try await withHandler { context in
            context.handler.didUpdateBluetoohState(.poweredOff)
            context.handler.didUpdateFoundDevices(devices: [:])
            #expect(context.webViewController.evaluateJavaScriptCallCount == 0)
        }
    }

    // MARK: - Outgoing commands

    @Test func aCommandThatFailsToSendIsRetried() async throws {
        try await withHandler { context in
            var succeeded: Bool?
            context.handler.sendExternalBusCommandWithRetry(
                command: .kioskModeSet,
                payload: ["enable": true],
                maxAttempts: 2,
                retryDelay: .milliseconds(10),
                acknowledgementTimeout: .milliseconds(10),
                completion: { succeeded = $0 }
            )

            let expectation2 = await waitUntil { context.webViewController.evaluateJavaScriptCallCount == 1 }
            #expect(expectation2)
            context.webViewController.lastEvaluatedJavaScriptCompletion?(nil, TestError.failed)

            let expectation3 = await waitUntil { context.webViewController.evaluateJavaScriptCallCount == 2 }
            #expect(expectation3)
            context.webViewController.lastEvaluatedJavaScriptCompletion?(nil, nil)
            let expectation4 = await waitUntil { succeeded != nil }
            #expect(expectation4)
            #expect(succeeded == true)
        }
    }

    @Test func aCommandWithoutACompletionIsStillSent() async throws {
        try await withHandler { context in
            context.handler.sendExternalBusCommandWithRetry(command: .kioskModeSet, payload: ["enable": false])

            let expectation5 = await waitUntil { context.webViewController.evaluateJavaScriptCallCount == 1 }
            #expect(expectation5)
            #expect(
                lastBusMessage(context.webViewController)?["command"] as? String
                    == WebViewExternalBusOutgoingMessage.kioskModeSet.rawValue
            )
        }
    }

    @Test func aResultForAnUnknownCommandIsIgnored() async throws {
        try await withHandler { context in
            context.handler.handleExternalMessage(["type": "result", "id": 999, "success": true])
            context.handler.handleExternalMessage(["type": "result", "success": false])
            #expect(context.webViewController.evaluateJavaScriptCallCount == 0)
        }
    }

    // MARK: - Sidebar

    @Test func theSidebarRequestOpensTheTabBarMoreMenu() async throws {
        try await withHandler { context in
            var requests = 0
            let cancellable = NativeTabBarState.shared.moreRequests.sink { requests += 1 }
            defer { cancellable.cancel() }

            context.handler.handleExternalMessage(message("sidebar/show"))

            #expect(requests == 1)
        }
    }

    // MARK: - Focus

    @Test func aFocusAttemptThatErrorsIsNotRetried() async throws {
        try await withHandler { context in
            context.handler.handleExternalMessage(message(
                "focus_element",
                payload: ["element_id": "combo-box"]
            ))
            #expect(context.webViewController.evaluateJavaScriptCallCount == 1)

            context.webViewController.lastEvaluatedJavaScriptCompletion?(nil, TestError.failed)
            // A retry would come back through the main queue after the retry interval.
            try await Task.sleep(for: .seconds(WebViewExternalMessageHandler.elementFocusRetryInterval * 3))

            #expect(context.webViewController.evaluateJavaScriptCallCount == 1)
        }
    }

    // MARK: - Assist

    @Test func onTheMacAssistOpensInItsOwnWindow() async throws {
        try await withHandler { context in
            let spy = SpySceneSessionActivator()
            spy.connectedScenes = []
            let previousApplication = Current.sceneManager.application
            let previousIsCatalyst = Current.isMac
            Current.sceneManager.application = { spy }
            Current.isMac = true
            defer {
                Current.sceneManager.application = previousApplication
                Current.isMac = previousIsCatalyst
            }

            context.handler.showAssist(server: context.webViewController.server, pipeline: "pipeline")

            #expect(spy.requests.map(\.userActivity?.activityType) == [SceneActivity.assist.activityIdentifier])
            #expect(!context.webViewController.presentOverlayControllerCalled)
        }
    }

    // MARK: - Improv scanning

    /// A Mac never answers the request, so there the permission screen would lead nowhere.
    @Test(arguments: [true, false])
    func bluetoothIsAskedForBeforeTheFirstScanExceptOnAMac(isMac: Bool) async throws {
        Current.isMac = isMac
        let improv = SpyImprovManager()
        try await withHandler(improvManager: improv) { context in
            context.handler.scanImprov(bluetoothPermission: .notDetermined)

            #expect(improv.scans == 0)
            #expect(context.webViewController.presentOverlayControllerCalled == !isMac)
        }
    }

    @Test func scanningForImprovNeedsBluetooth() async throws {
        let improv = SpyImprovManager()
        try await withHandler(improvManager: improv) { context in
            context.handler.handleExternalMessage(message("improv/scan"))

            switch Current.bluetoothPermissionStatus {
            case .allowedAlways:
                #expect(improv.scans == 1)
                #expect(improv.delegate === context.handler)
            case .denied, .restricted:
                #expect(improv.scans == 0)
                #expect(!context.webViewController.presentOverlayControllerCalled)
            default:
                // Not asked yet: the permission screen comes first.
                #expect(improv.scans == 0)
                #expect(context.webViewController.overlayedController is UIHostingController<BluetoothPermissionView>)
            }
        }
    }

    @Test func aRunningImprovScanIsStoppedAndBluetoothComingOnStartsOne() async throws {
        let improv = SpyImprovManager()
        try await withHandler(improvManager: improv) { context in
            context.handler.stopImprovScanIfNeeded()
            #expect(improv.stops == 0)

            improv.scanInProgress = true
            context.handler.stopImprovScanIfNeeded()
            #expect(improv.stops == 1)

            context.handler.didUpdateBluetoohState(.poweredOn)
            #expect(improv.scans == 1)
        }
    }

    // MARK: - Matter commissioning

    /// Runs `body` with Matter commissioning and the Thread credential store stubbed, restoring both after.
    private func withMatter(
        commission: @escaping (Server) -> Promise<String?>,
        threadClient: StubThreadClient,
        _ body: () async throws -> Void
    ) async rethrows {
        let previousCommission = Current.matter.commission
        let previousThreadClient = Current.matter.threadClientService
        Current.matter.commission = commission
        Current.matter.threadClientService = threadClient
        defer {
            Current.matter.commission = previousCommission
            Current.matter.threadClientService = previousThreadClient
            Current.settingsStore.matterLastPreferredNetWorkMacExtendedAddress = nil
            Current.settingsStore.matterLastPreferredNetWorkActiveOperationalDataset = nil
            Current.settingsStore.matterLastPreferredNetWorkExtendedPANID = nil
        }
        try await body()
    }

    private let preferredNetwork: [String: Any] = [
        "mac_extended_address": "mac",
        "active_operational_dataset": "dataset",
        "extended_pan_id": "panid",
    ]

    @Test func thePreferredThreadNetworkIsSavedBeforeCommissioning() async throws {
        let threadClient = StubThreadClient()
        var commissioned = 0
        try await withMatter(commission: { _ in commissioned += 1
            return .value("Plug")
        }, threadClient: threadClient) {
            try await withHandler { context in
                context.handler.handleExternalMessage(message("matter/commission", payload: preferredNetwork))

                #expect(threadClient.savedCredentials.map(\.macExtendedAddress) == ["mac"])
                #expect(threadClient.savedCredentials.map(\.operationalDataSet) == ["dataset"])
                #expect(Current.settingsStore.matterLastPreferredNetWorkMacExtendedAddress == "mac")
                #expect(Current.settingsStore.matterLastPreferredNetWorkActiveOperationalDataset == "dataset")
                #expect(Current.settingsStore.matterLastPreferredNetWorkExtendedPANID == "panid")
                #expect(commissioned == 1)
                let finished = await waitUntil {
                    lastBusMessage(context.webViewController)?["command"] as? String
                        == WebViewExternalBusOutgoingMessage.matterCommissionFinish.rawValue
                }
                #expect(finished)
            }
        }
    }

    @Test func aThreadNetworkThatCannotBeSavedAsksBeforeCommissioningAnyway() async throws {
        let threadClient = StubThreadClient()
        threadClient.saveError = TestError.failed
        var commissioned = 0
        try await withMatter(commission: { _ in commissioned += 1
            return .value(nil)
        }, threadClient: threadClient) {
            try await withHandler { context in
                context.handler.handleExternalMessage(message("matter/commission", payload: preferredNetwork))

                let alert = try #require(context.webViewController.overlayedController as? UIAlertController)
                #expect(alert.actions.map(\.title) == [L10n.cancelLabel, L10n.continueLabel])
                #expect(commissioned == 0)

                alert.actions[1].ha_handler(alert.actions[1])
                #expect(commissioned == 1)
            }
        }
    }

    @Test func aFailedCommissioningIsReportedToTheFrontend() async throws {
        try await withMatter(commission: { _ in .init(error: TestError.failed) }, threadClient: StubThreadClient()) {
            try await withHandler { context in
                context.handler.handleExternalMessage(message("matter/commission"))

                let finished = await waitUntil {
                    lastBusMessage(context.webViewController)?["command"] as? String
                        == WebViewExternalBusOutgoingMessage.matterCommissionFinish.rawValue
                }
                #expect(finished)
                let payload = lastBusMessage(context.webViewController)?["payload"] as? [String: Any]
                #expect(payload?["success"] as? Bool == false)
            }
        }
    }

    // MARK: - Outgoing messages

    @Test func aMessageThatCannotBeEncodedIsNotSent() async throws {
        try await withHandler { context in
            var failed = false
            let sent = context.handler.sendExternalBus(message: .init(
                command: "test/command",
                payload: ["when": Date()]
            ))
            sent.catch { _ in failed = true }

            let rejected = await waitUntil { failed }
            #expect(rejected)
            #expect(context.webViewController.evaluateJavaScriptCallCount == 0)
        }
    }

    @Test func aNewerCommandSupersedesOneAwaitingAcknowledgement() async throws {
        try await withHandler { context in
            var firstResults: [Bool] = []
            var secondResults: [Bool] = []
            context.handler.sendExternalBusCommandWithRetry(
                command: .kioskModeSet,
                payload: ["enable": true],
                maxAttempts: 2,
                retryDelay: .milliseconds(10),
                acknowledgementTimeout: .milliseconds(200),
                completion: { firstResults.append($0) }
            )
            let sentFirst = await waitUntil { context.webViewController.evaluateJavaScriptCallCount == 1 }
            #expect(sentFirst)
            // The first command reached the frontend and now waits out its acknowledgement window.
            context.webViewController.lastEvaluatedJavaScriptCompletion?(nil, nil)
            await withCheckedContinuation { continuation in
                DispatchQueue.main.async { continuation.resume() }
            }

            context.handler.sendExternalBusCommandWithRetry(
                command: .kioskModeSet,
                payload: ["enable": false],
                maxAttempts: 2,
                retryDelay: .milliseconds(10),
                acknowledgementTimeout: .milliseconds(10),
                completion: { secondResults.append($0) }
            )
            let sentSecond = await waitUntil { context.webViewController.evaluateJavaScriptCallCount == 2 }
            #expect(sentSecond)
            context.webViewController.lastEvaluatedJavaScriptCompletion?(nil, nil)

            let acknowledged = await waitUntil { !secondResults.isEmpty }
            #expect(acknowledged)
            #expect(secondResults == [true])
            // Well past the first command's window, which was cancelled rather than acknowledged.
            try await Task.sleep(for: .milliseconds(400))
            #expect(firstResults.isEmpty)
        }
    }

    // MARK: - Add to

    @Test func anAddToTagWriteThatFailsIsDropped() async throws {
        try await withHandler { context in
            context.tags.writeDeeplinkResult = .init(error: TestError.failed)
            let payload = try ExternalEntityAddToAction.from(action: NFCTagAction()).appPayload

            context.handler.handleExternalMessage(message(
                "entity/add_to",
                payload: ["entity_id": "light.kitchen", "app_payload": payload]
            ))

            let attempted = await waitUntil { !context.tags.writtenDeeplinks.isEmpty }
            #expect(attempted)
            #expect(!context.webViewController.presentOverlayControllerCalled)
        }
    }
}
