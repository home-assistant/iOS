import Foundation
import PromiseKit
@testable import Shared
import XCTest

class PhoneCallSensorTests: LabsSensorTestCase {
    func testIdleWithoutCalls() throws {
        Current.systemStatus.phoneCalls = { [] }

        let call = try hang(PhoneCallSensor(request: request).sensors())[0]

        XCTAssertEqual(call.UniqueID, "phone_call")
        XCTAssertEqual(call.Name, "Phone Call")
        XCTAssertEqual(call.State as? String, "idle")
        XCTAssertEqual(call.Icon, "mdi:phone-hangup")
        XCTAssertEqual(call.Attributes?["Calls"] as? Int, 0)
    }

    func testReportsTheCallThatMattersMost() throws {
        for (calls, expected, icon) in [
            ([PhoneCallState.ringing], "ringing", "mdi:phone-ring"),
            ([.dialing], "dialing", "mdi:phone-outgoing"),
            ([.onHold], "on_hold", "mdi:phone-paused"),
            ([.onHold, .ringing], "ringing", "mdi:phone-ring"),
            ([.ringing, .active], "active", "mdi:phone-in-talk"),
            ([.ended], "idle", "mdi:phone-hangup"),
        ] {
            Current.systemStatus.phoneCalls = { calls }

            let call = try hang(PhoneCallSensor(request: request).sensors())[0]

            XCTAssertEqual(call.State as? String, expected, "\(calls)")
            XCTAssertEqual(call.Icon, icon, "\(calls)")
            XCTAssertEqual(call.Attributes?["Calls"] as? Int, calls.filter { $0 != .ended }.count)
        }
    }

    func testCallKitFlagsMapToAState() {
        XCTAssertEqual(PhoneCallState(hasEnded: true, hasConnected: true, isOutgoing: false, isOnHold: false), .ended)
        XCTAssertEqual(PhoneCallState(hasEnded: false, hasConnected: true, isOutgoing: false, isOnHold: true), .onHold)
        XCTAssertEqual(PhoneCallState(hasEnded: false, hasConnected: true, isOutgoing: true, isOnHold: false), .active)
        XCTAssertEqual(
            PhoneCallState(hasEnded: false, hasConnected: false, isOutgoing: true, isOnHold: false),
            .dialing
        )
        XCTAssertEqual(
            PhoneCallState(hasEnded: false, hasConnected: false, isOutgoing: false, isOnHold: false),
            .ringing
        )
    }

    func testTheSignalerStartsTheObserverAndFollowsIt() {
        var signals = 0
        let signaler = PhoneCallSensorUpdateSignaler(signal: { signals += 1 })

        let center = NotificationCenter()
        signaler.notificationCenter = center
        let observer = Current.systemStatus.phoneCallObserver

        signaler.observe()
        center.post(name: PhoneCallObserver.didChangeNotification, object: PhoneCallObserver())
        center.post(name: PhoneCallObserver.didChangeNotification, object: observer)
        signaler.stopObserving()
        center.post(name: PhoneCallObserver.didChangeNotification, object: observer)

        XCTAssertEqual(signals, 1)
    }

    func testTheRealObserverHasNoCallsInTests() {
        XCTAssertEqual(PhoneCallObserver().calls, [])
    }
}
