import Foundation
import PromiseKit
@testable import Shared
import XCTest

class WebhookResponseLiveActivityTests: XCTestCase {
    private var api: HomeAssistantAPI!

    enum TestError: Error {
        case any
    }

    override func setUp() {
        super.setUp()

        api = HomeAssistantAPI(server: .fake())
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

    func testHandleReturnsDefaultForSuccessAndFailure() throws {
        let handler = WebhookResponseLiveActivity(api: api)
        let request = WebhookRequest(type: "live_activity_token", data: ["tag": "timer"])

        let successResult = try hang(handler.handle(request: .value(request), result: .value(["ok": true])))
        XCTAssertNil(successResult.notification)

        let failureResult = try hang(handler.handle(request: .value(request), result: Promise(error: TestError.any)))
        XCTAssertNil(failureResult.notification)
    }
}
