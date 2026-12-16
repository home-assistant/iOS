#if canImport(ActivityKit)
import ActivityKit
import Foundation
@testable import Shared
import XCTest

/// The start hand-off queue the PushProvider extension fills, and the app-side observers that drain it
/// when the extension's Darwin signal arrives.
@available(iOS 17.2, *)
final class LiveActivityPendingStartTests: XCTestCase {
    private var mockRegistry: MockLiveActivityRegistry!
    private var previousRegistry: LiveActivityRegistryProtocol?

    override func setUp() {
        super.setUp()
        previousRegistry = Current.liveActivityRegistry
        mockRegistry = MockLiveActivityRegistry()
        Current.liveActivityRegistry = mockRegistry
        clearAppGroupState()
    }

    override func tearDown() {
        clearAppGroupState()
        Current.liveActivityRegistry = previousRegistry
        mockRegistry = nil
        super.tearDown()
    }

    private func clearAppGroupState() {
        _ = LiveActivityPendingEnd.drainAll()
        _ = LiveActivityPendingStart.drainAll()
        _ = LiveActivityLocalPushResult.take(confirmIDs: ["start-confirm-1"])
    }

    private func request(tag: String, message: String = "m", confirmID: String? = nil) -> LiveActivityPendingStart
        .Request {
        LiveActivityPendingStart.Request(
            tag: tag,
            title: "T",
            serverWebhookId: nil,
            state: HandlerStartOrUpdateLiveActivity.contentState(from: ["message": message]),
            confirmID: confirmID,
            alert: false
        )
    }

    func testAppend_rejectsInvalidTag() {
        LiveActivityPendingStart.append(request(tag: "not a valid tag!"))

        XCTAssertTrue(LiveActivityPendingStart.drainAll().isEmpty)
    }

    func testRemove_keepsOtherTags() {
        LiveActivityPendingStart.append(request(tag: "a"))
        LiveActivityPendingStart.append(request(tag: "b"))
        LiveActivityPendingStart.remove(tag: "a")

        XCTAssertEqual(LiveActivityPendingStart.drainAll().map(\.tag), ["b"])
    }

    func testRemove_unknownTagLeavesQueueAlone() {
        LiveActivityPendingStart.append(request(tag: "a"))
        LiveActivityPendingStart.remove(tag: "other")

        XCTAssertEqual(LiveActivityPendingStart.drainAll().map(\.tag), ["a"])
    }

    func testDrainAll_dropsUndecodableQueue() {
        let defaults = UserDefaults(suiteName: AppConstants.AppGroupID)
        defaults?.set(Data("not json".utf8), forKey: "liveActivityPendingStartRequests")

        XCTAssertTrue(LiveActivityPendingStart.drainAll().isEmpty)
        XCTAssertNil(defaults?.data(forKey: "liveActivityPendingStartRequests"))
    }

    func testStartObserver_drainsQueueOnDarwinSignal() {
        let observer = LiveActivityPendingStartObserver()
        LiveActivityPendingStart.append(request(tag: "signalled", message: "hello"))
        LiveActivityPendingStart.postDarwinSignal()

        waitUntil { !mockRegistry.startOrUpdateCalls.isEmpty }
        XCTAssertEqual(mockRegistry.startOrUpdateCalls.map(\.tag), ["signalled"])
        XCTAssertEqual(mockRegistry.startOrUpdateCalls.map(\.state.message), ["hello"])
        withExtendedLifetime(observer) {}
    }

    func testStartObserver_instanceDrainReportsPresentation() {
        let observer = LiveActivityPendingStartObserver()
        LiveActivityPendingStart.append(request(tag: "direct", confirmID: "start-confirm-1"))
        observer.drain()

        XCTAssertEqual(waitForLocalPushResult("start-confirm-1"), .presented)
        XCTAssertEqual(mockRegistry.startOrUpdateCalls.map(\.tag), ["direct"])
    }

    func testEndObserver_drainsQueueOnDarwinSignal() {
        let observer = LiveActivityPendingEndObserver()
        LiveActivityPendingEnd.append(tag: "ended")
        LiveActivityPendingEnd.postDarwinSignal()

        waitUntil { !mockRegistry.endCalls.isEmpty }
        XCTAssertEqual(mockRegistry.endCalls.map(\.tag), ["ended"])
        withExtendedLifetime(observer) {}
    }

    func testEndObserver_instanceDrainEndsQueuedTag() {
        let observer = LiveActivityPendingEndObserver()
        LiveActivityPendingEnd.append(tag: "ended-directly")
        observer.drain()

        waitUntil { !mockRegistry.endCalls.isEmpty }
        XCTAssertEqual(mockRegistry.endCalls.map(\.tag), ["ended-directly"])
    }

    private func waitUntil(_ condition: () -> Bool) {
        let deadline = Date().addingTimeInterval(30)
        while !condition(), Date() < deadline {
            RunLoop.current.run(until: Date().addingTimeInterval(0.05))
        }
    }

    private func waitForLocalPushResult(_ confirmID: String) -> LiveActivityLocalPushResult.Outcome? {
        var outcome: LiveActivityLocalPushResult.Outcome?
        waitUntil {
            outcome = LiveActivityLocalPushResult.take(confirmIDs: [confirmID])[confirmID]
            return outcome != nil
        }
        return outcome
    }
}
#endif
