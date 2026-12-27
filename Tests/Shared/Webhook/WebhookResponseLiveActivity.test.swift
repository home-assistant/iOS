import Foundation
import PromiseKit
@testable import Shared
import XCTest

class WebhookResponseLiveActivityTests: XCTestCase {
    private var api: HomeAssistantAPI!
    private var originalWebhooks: WebhookManager!
    private var recordingWebhooks: RecordingWebhooks!

    enum TestError: Error {
        case any
    }

    private final class RecordingWebhooks: WebhookManager {
        private let lock = NSLock()
        private var recordedTypes: [(type: String, tag: String?)] = []
        private var _sendEphemeralError: Error?

        var sendEphemeralError: Error? {
            get {
                lock.lock()
                defer { lock.unlock() }
                return _sendEphemeralError
            }
            set {
                lock.lock()
                defer { lock.unlock() }
                _sendEphemeralError = newValue
            }
        }

        var recorded: [(type: String, tag: String?)] {
            lock.lock()
            defer { lock.unlock() }
            return recordedTypes
        }

        override func sendEphemeral(server: Server, request: WebhookRequest) -> Promise<Void> {
            let tag = (request.data as? [String: Any])?["tag"] as? String
            lock.lock()
            recordedTypes.append((request.type, tag))
            let error = _sendEphemeralError
            lock.unlock()
            if let error {
                return .init(error: error)
            }
            return .value(())
        }
    }

    override func setUp() {
        super.setUp()
        originalWebhooks = Current.webhooks
        recordingWebhooks = RecordingWebhooks()
        Current.webhooks = recordingWebhooks
        api = HomeAssistantAPI(server: .fake())
    }

    override func tearDown() {
        Current.webhooks = originalWebhooks
        originalWebhooks = nil
        recordingWebhooks = nil
        api = nil
        super.tearDown()
    }

    func testReplacementMatchesTagOnly() {
        let tokenA1 = WebhookRequest(type: "live_activity_token", data: ["tag": "timer", "push_token": "old"])
        let tokenA2 = WebhookRequest(type: "live_activity_token", data: ["tag": "timer", "push_token": "new"])
        let tokenB = WebhookRequest(type: "live_activity_token", data: ["tag": "other", "push_token": "other"])
        let noTag = WebhookRequest(type: "live_activity_token", data: [:])

        XCTAssertTrue(WebhookResponseLiveActivity.shouldReplace(request: tokenA2, with: tokenA1))
        XCTAssertFalse(WebhookResponseLiveActivity.shouldReplace(request: tokenB, with: tokenA1))
        XCTAssertFalse(WebhookResponseLiveActivity.shouldReplace(request: noTag, with: tokenA1))
        XCTAssertEqual(WebhookResponseIdentifier.liveActivity.rawValue, "liveActivity")
    }

    func testShouldReplaceTaskAndCancelPredicateFenceGenerationsAndRetireLegacyUploads() {
        let serverID = Identifier<Server>(rawValue: "server-1")
        let otherServerID = Identifier<Server>(rawValue: "server-2")
        let tokenOld = WebhookRequest(type: "live_activity_token", data: ["tag": "timer", "push_token": "old"])
        let tokenNew = WebhookRequest(type: "live_activity_token", data: ["tag": "timer", "push_token": "new"])
        let otherUnhandled = WebhookRequest(type: "fire_event", data: ["tag": "timer"])

        let gen1 = WebhookPersisted(server: serverID, request: tokenOld, identifier: .liveActivity, generation: 1)
        let gen2 = WebhookPersisted(server: serverID, request: tokenNew, identifier: .liveActivity, generation: 2)
        let gen2OtherServer = WebhookPersisted(
            server: otherServerID,
            request: tokenNew,
            identifier: .liveActivity,
            generation: 2
        )
        let legacyToken = WebhookPersisted(server: serverID, request: tokenOld, identifier: .unhandled)
        let unrelatedUnhandled = WebhookPersisted(server: serverID, request: otherUnhandled, identifier: .unhandled)

        XCTAssertTrue(WebhookManager.shouldReplaceTask(
            newType: WebhookResponseLiveActivity.self,
            newPersisted: gen2,
            thisType: WebhookResponseLiveActivity.self,
            thisPersisted: gen1
        ))
        XCTAssertFalse(WebhookManager.shouldReplaceTask(
            newType: WebhookResponseLiveActivity.self,
            newPersisted: gen1,
            thisType: WebhookResponseLiveActivity.self,
            thisPersisted: gen2
        ))
        XCTAssertFalse(WebhookManager.shouldReplaceTask(
            newType: WebhookResponseLiveActivity.self,
            newPersisted: gen2OtherServer,
            thisType: WebhookResponseLiveActivity.self,
            thisPersisted: gen1
        ))
        XCTAssertTrue(WebhookManager.shouldReplaceTask(
            newType: WebhookResponseLiveActivity.self,
            newPersisted: gen2,
            thisType: WebhookResponseUnhandled.self,
            thisPersisted: legacyToken
        ))
        XCTAssertFalse(WebhookManager.shouldReplaceTask(
            newType: WebhookResponseLiveActivity.self,
            newPersisted: gen2,
            thisType: WebhookResponseUnhandled.self,
            thisPersisted: unrelatedUnhandled
        ))

        XCTAssertTrue(WebhookManager.isCancellableLiveActivityUpload(gen1, forTag: "timer", upToGeneration: 1))
        XCTAssertFalse(WebhookManager.isCancellableLiveActivityUpload(gen2, forTag: "timer", upToGeneration: 1))
        XCTAssertFalse(WebhookManager.isCancellableLiveActivityUpload(gen1, forTag: "other", upToGeneration: 2))
        XCTAssertTrue(WebhookManager.isCancellableLiveActivityUpload(legacyToken, forTag: "timer", upToGeneration: 1))
        XCTAssertFalse(
            WebhookManager.isCancellableLiveActivityUpload(unrelatedUnhandled, forTag: "timer", upToGeneration: 1)
        )
    }

    func testHandleReturnsDefaultAndReconcilesBackgroundDelivery() throws {
        let handler = WebhookResponseLiveActivity(api: api)
        let request = WebhookRequest(
            type: "live_activity_token",
            data: ["tag": "reconcile-ended", "push_token": "dead"]
        )

        let success = handler.handle(request: .value(request), result: .value(["ok": true]))
        XCTAssertNil(try hang(Promise(success)).notification)
        XCTAssertTrue(recordingWebhooks.recorded.isEmpty)

        let failure = handler.handle(request: .value(request), result: Promise(error: TestError.any))
        XCTAssertNil(try hang(Promise(failure)).notification)

        #if os(iOS) && !targetEnvironment(macCatalyst)
        if #available(iOS 17.2, *) {
            let suiteName = "webhook-la-reconcile-\(UUID().uuidString)"
            let defaults = UserDefaults(suiteName: suiteName)
            defer { defaults?.removePersistentDomain(forName: suiteName) }

            // 1. Current generation + matching activity records the token.
            LiveActivityRegistry.reconcileBackgroundTokenDelivery(
                tag: "reconcile-active",
                tokenHex: "beef",
                activityID: "activity-42",
                isCurrentGeneration: true,
                server: api.server,
                defaults: defaults,
                runningActivities: [(id: "activity-42", tag: "reconcile-active", pushTokenHex: "beef")]
            )
            XCTAssertEqual(
                defaults?.stringArray(forKey: LiveActivityRegistry.reportedTokenTagsKey),
                ["reconcile-active"]
            )

            // 2. Stale generation, mismatched survivor activity, or nil live token with newer stored
            // token neither overwrites nor dismisses.
            LiveActivityRegistry.reconcileBackgroundTokenDelivery(
                tag: "reconcile-active",
                tokenHex: "old0",
                activityID: "activity-41",
                isCurrentGeneration: true,
                server: api.server,
                defaults: defaults,
                runningActivities: [(id: "activity-42", tag: "reconcile-active", pushTokenHex: "beef")]
            )
            LiveActivityRegistry.reconcileBackgroundTokenDelivery(
                tag: "reconcile-active",
                tokenHex: "old1",
                activityID: "activity-42",
                isCurrentGeneration: false,
                server: api.server,
                defaults: defaults,
                runningActivities: [(id: "activity-42", tag: "reconcile-active", pushTokenHex: "beef")]
            )
            LiveActivityRegistry.reconcileBackgroundTokenDelivery(
                tag: "reconcile-active",
                tokenHex: "old2",
                activityID: "activity-42",
                isCurrentGeneration: true,
                server: api.server,
                defaults: defaults,
                runningActivities: [(id: "activity-42", tag: "reconcile-active", pushTokenHex: nil)]
            )
            let records = defaults?.dictionary(forKey: LiveActivityRegistry.reportedTokenRecordsKey)
            let activeRecord = records?["reconcile-active"] as? [String: Any]
            XCTAssertEqual(activeRecord?["tokenHex"] as? String, "beef")
            XCTAssertTrue(recordingWebhooks.recorded.isEmpty)

            // 3. Ended activity with failing dismiss keeps tag persisted for next launch retry.
            recordingWebhooks.sendEphemeralError = TestError.any
            LiveActivityRegistry.reconcileBackgroundTokenDelivery(
                tag: "reconcile-ended",
                tokenHex: "dead",
                activityID: "activity-99",
                isCurrentGeneration: true,
                server: api.server,
                defaults: defaults,
                runningActivities: []
            )
            let failedSent = expectation(for: NSPredicate { [recordingWebhooks] _, _ in
                recordingWebhooks?.recorded.contains {
                    $0.type == LiveActivityRegistry.webhookTypeDismissed && $0.tag == "reconcile-ended"
                } == true
            }, evaluatedWith: nil)
            wait(for: [failedSent], timeout: 5.0)
            let persistedTags = Set(defaults?.stringArray(forKey: LiveActivityRegistry.reportedTokenTagsKey) ?? [])
            XCTAssertTrue(persistedTags.contains("reconcile-ended"))

            // 4. Multi-server pending dismissal: Server B fails, Server A succeeds -> tag stays persisted
            // for Server B, while single-server succeeding dismiss clears its tag.
            let secondServer = Server.fake()
            LiveActivityRegistry.reconcileBackgroundTokenDelivery(
                tag: "reconcile-multi",
                tokenHex: "cafe",
                activityID: "activity-7",
                isCurrentGeneration: true,
                server: secondServer,
                defaults: defaults,
                runningActivities: []
            )
            let multiFailedSent = expectation(for: NSPredicate { [recordingWebhooks] _, _ in
                recordingWebhooks?.recorded.contains {
                    $0.type == LiveActivityRegistry.webhookTypeDismissed && $0.tag == "reconcile-multi"
                } == true
            }, evaluatedWith: nil)
            wait(for: [multiFailedSent], timeout: 5.0)

            recordingWebhooks.sendEphemeralError = nil
            LiveActivityRegistry.reconcileBackgroundTokenDelivery(
                tag: "reconcile-ended",
                tokenHex: "dead",
                activityID: "activity-99",
                isCurrentGeneration: true,
                server: api.server,
                defaults: defaults,
                runningActivities: []
            )
            LiveActivityRegistry.reconcileBackgroundTokenDelivery(
                tag: "reconcile-multi",
                tokenHex: "cafe",
                activityID: "activity-7",
                isCurrentGeneration: true,
                server: api.server,
                defaults: defaults,
                runningActivities: []
            )
            let cleared = expectation(for: NSPredicate { _, _ in
                let tags = Set(defaults?.stringArray(forKey: LiveActivityRegistry.reportedTokenTagsKey) ?? [])
                let recs = defaults?.dictionary(forKey: LiveActivityRegistry.reportedTokenRecordsKey)
                let multiIDs = (recs?["reconcile-multi"] as? [String: Any])?["serverIDs"] as? [String]
                return !tags.contains("reconcile-ended") && multiIDs == [secondServer.identifier.rawValue]
            }, evaluatedWith: nil)
            wait(for: [cleared], timeout: 5.0)
            let remainingTags = Set(defaults?.stringArray(forKey: LiveActivityRegistry.reportedTokenTagsKey) ?? [])
            XCTAssertFalse(remainingTags.contains("reconcile-ended"))
            XCTAssertTrue(remainingTags.contains("reconcile-multi"))
        }
        #endif
    }
}
