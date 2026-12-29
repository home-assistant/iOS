import Foundation
@testable import HomeAssistant
import QuartzCore
import Testing

/// How the scanner follows the angle the system says to turn the camera's picture by.
@MainActor
struct BarcodeScannerRotationObserverTests {
    private final class FakeCoordinator: NSObject {
        @objc dynamic var angle: CGFloat = 90
    }

    @available(iOS 17, *)
    @Test func tellsTheAngleNowAndEachChange() {
        let coordinator = FakeCoordinator()
        var angles: [CGFloat] = []
        let observer = BarcodeScannerRotationObserver(source: coordinator, angle: \.angle) { angles.append($0) }

        coordinator.angle = 180
        coordinator.angle = 0

        withExtendedLifetime(observer) {
            #expect(angles == [90, 180, 0])
        }
    }

    @available(iOS 17, *)
    @Test func thereIsNothingToFollowWithoutACamera() {
        let observer = BarcodeScannerRotationObserver.following(nil, shownIn: CALayer()) { _ in }
        #expect(observer == nil)
    }
}
