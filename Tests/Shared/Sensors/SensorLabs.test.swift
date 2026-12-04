import Foundation
@testable import Shared
import XCTest

class SensorLabsTests: XCTestCase {
    func testTheLabsSensorsAreTheNewOnes() {
        for id in [
            WebhookSensorId.thermalState, .phoneCall, .lowDataMode, .expensiveNetwork, .vpn, .localIPAddress,
            .timeZone, .locale, .appearance, .screenOrientation, .carPlay, .audioOutputDevice, .appleWatch,
            .deviceLocked, .nowPlaying, .nextCalendarEvent,
        ] {
            XCTAssertTrue(SensorLabs.isLabs(uniqueID: id.rawValue), id.rawValue)
        }
        for metric in HealthKitMetric.labsMetrics {
            XCTAssertTrue(SensorLabs.isLabs(uniqueID: metric.uniqueID), metric.uniqueID)
        }
        XCTAssertFalse(SensorLabs.isLabs(uniqueID: WebhookSensorId.focus.rawValue))
        XCTAssertFalse(SensorLabs.isLabs(uniqueID: "health_steps"))
        XCTAssertFalse(SensorLabs.isLabs(uniqueID: nil))
    }
}
