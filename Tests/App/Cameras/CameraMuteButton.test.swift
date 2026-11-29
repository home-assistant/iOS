@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SnapshotTesting
import SwiftUI
import XCTest

@MainActor
final class CameraMuteButtonSnapshotTests: XCTestCase {
    func testMutedCameraMuteButton() {
        assertButton(isMuted: true)
    }

    func testUnmutedCameraMuteButton() {
        assertButton(isMuted: false)
    }

    private func assertButton(
        isMuted: Bool,
        testName: String = #function,
        line: UInt = #line
    ) {
        assertLightDarkSnapshots(
            of: ZStack {
                LinearGradient(colors: [.gray, .black], startPoint: .top, endPoint: .bottom)
                CameraMuteButton(isMuted: isMuted, action: {})
            }
            .frame(width: 76, height: 76),
            drawHierarchyInKeyWindow: true,
            layout: .fixed(width: 76, height: 76),
            testName: testName,
            line: line
        )
    }
}
