import Foundation
import PromiseKit
@testable import Shared
import XCTest

/// Gives each Labs sensor test a fresh `SystemStatusWrapper` to inject into, and puts the real one
/// back afterwards.
class LabsSensorTestCase: XCTestCase {
    let request = SensorProviderRequest(
        reason: .trigger("unit-test"),
        dependencies: .init(),
        location: nil,
        serverVersion: Version()
    )

    private var previousSystemStatus: SystemStatusWrapper!
    private var previousDate: (() -> Date)!

    override func setUp() {
        super.setUp()
        previousSystemStatus = Current.systemStatus
        previousDate = Current.date
        Current.systemStatus = SystemStatusWrapper()
    }

    override func tearDown() {
        Current.systemStatus = previousSystemStatus
        Current.date = previousDate
        super.tearDown()
    }

    func sensor(_ id: WebhookSensorId, in sensors: [WebhookSensor]) throws -> WebhookSensor {
        try XCTUnwrap(sensors.first { $0.UniqueID == id.rawValue }, "no \(id.rawValue) sensor")
    }
}
