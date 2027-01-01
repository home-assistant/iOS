@testable import HomeAssistant
import Shared
import SwiftUI
import Testing
import UIKit

@MainActor
struct CameraStreamTypeBadgeTests {
    @Test func everyStreamTypeHasItsOwnName() {
        #expect(CameraPlayerType.webRTC.displayName == "WebRTC")
        #expect(CameraPlayerType.hls.displayName == "HLS")
        #expect(CameraPlayerType.mjpeg.displayName == "MJPEG")
    }

    @Test(arguments: [CameraPlayerType.webRTC, .hls, .mjpeg])
    func theBadgeFitsItsName(playerType: CameraPlayerType) {
        let controller = UIHostingController(rootView: CameraStreamTypeBadge(playerType: playerType))

        let size = controller.sizeThatFits(in: CGSize(width: 390, height: 844))

        #expect(size.width > 0)
        #expect(size.height > 0)
        #expect(size.width < 390)
    }
}
