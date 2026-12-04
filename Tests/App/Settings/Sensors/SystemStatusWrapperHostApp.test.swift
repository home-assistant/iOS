@testable import HomeAssistant
@testable import Shared
import UIKit
import XCTest

/// The readings that ask the app itself, inside the test host where there is one to ask.
final class SystemStatusWrapperHostAppTests: XCTestCase {
    func testTheAppAnswersForItsScene() {
        let previousApplication = Current.application
        defer { Current.application = previousApplication }
        Current.application = { UIApplication.shared }
        let status = SystemStatusWrapper()

        let style = status.userInterfaceStyle()
        let orientation = status.interfaceOrientation()
        let isProtectedDataAvailable = status.isProtectedDataAvailable()

        // A host with no window scene yet has no style or orientation to give; the device is unlocked.
        XCTAssertEqual(style == nil, orientation == nil)
        XCTAssertEqual(isProtectedDataAvailable, true)
    }
}
