@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SnapshotTesting
import SwiftUI
import XCTest

@MainActor
final class CameraStreamTypeBadgeSnapshotTests: XCTestCase {
    func testWebRTCStreamTypeBadge() {
        assertBadge(.webRTC)
    }

    func testHLSStreamTypeBadge() {
        assertBadge(.hls)
    }

    func testMJPEGStreamTypeBadge() {
        assertBadge(.mjpeg)
    }

    private func assertBadge(
        _ playerType: CameraPlayerType,
        testName: String = #function,
        line: UInt = #line
    ) {
        assertLightDarkSnapshots(
            of: ZStack {
                LinearGradient(colors: [.gray, .black], startPoint: .top, endPoint: .bottom)
                CameraStreamTypeBadge(playerType: playerType)
            }
            .frame(width: 120, height: 48),
            drawHierarchyInKeyWindow: true,
            layout: .fixed(width: 120, height: 48),
            testName: testName,
            line: line
        )
    }
}
