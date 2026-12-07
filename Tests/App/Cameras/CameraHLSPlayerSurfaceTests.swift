import AVFoundation
@testable import HomeAssistant
import SwiftUI
import Testing
import UIKit

@MainActor
struct CameraHLSPlayerSurfaceTests {
    private func waitUntil(timeout: TimeInterval = 30, _ condition: () -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition(), Date() < deadline {
            try? await Task.sleep(for: .milliseconds(10))
        }
        return condition()
    }

    private func playerView(in view: UIView) -> CameraHLSPlayerSurface.PlayerView? {
        if let playerView = view as? CameraHLSPlayerSurface.PlayerView {
            return playerView
        }
        return view.subviews.lazy.compactMap { playerView(in: $0) }.first
    }

    @Test func theSurfaceDrawsThePictureAndNothingElse() {
        let view = CameraHLSPlayerSurface.PlayerView()
        let layer = view.layer as? AVPlayerLayer

        #expect(layer != nil)
        #expect(layer?.videoGravity == .resizeAspect)
        #expect(!view.isUserInteractionEnabled)
        #expect(view.player == nil)
    }

    @Test func theSurfaceShowsThePlayerItIsGiven() {
        let view = CameraHLSPlayerSurface.PlayerView()
        let player = AVPlayer()

        view.player = player
        view.player = player
        #expect(view.player === player)
        #expect((view.layer as? AVPlayerLayer)?.player === player)

        view.player = nil
        #expect(view.player == nil)
    }

    @Test func aHostedSurfaceIsHandedItsPlayerAndLetsGoOfItWhenDismantled() async {
        let player = AVPlayer()
        let controller = UIHostingController(rootView: CameraHLSPlayerSurface(player: player))
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.rootViewController = controller
        window.isHidden = false
        controller.view.layoutIfNeeded()
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }

        let isMounted = await waitUntil { playerView(in: controller.view)?.player === player }
        #expect(isMounted)
        guard let mounted = playerView(in: controller.view) else { return }

        CameraHLSPlayerSurface.dismantleUIView(mounted, coordinator: ())
        #expect(mounted.player == nil)
    }
}
