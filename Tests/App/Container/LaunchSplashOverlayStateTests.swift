import CoreGraphics
import Foundation
@testable import HomeAssistant
import Testing

/// The preview replay of the splash hand-off: back to the splash, then the hero again.
@MainActor
struct LaunchSplashOverlayStateTests {
    @Test func replayingRunsTheHeroAgainOnTheLastLogoFrame() async {
        let state = LaunchSplashOverlayState()
        let frame = CGRect(x: 10, y: 20, width: 80, height: 80)
        state.registerDestinationLogoFrame(frame)
        state.fadeOut()
        state.finish()
        #expect(state.phase == .finished)

        state.replayForPreviews()
        #expect(state.phase == .waiting)

        let deadline = Date().addingTimeInterval(30)
        while state.phase == .waiting, Date() < deadline {
            try? await Task.sleep(for: .milliseconds(20))
        }
        #expect(state.phase == .matching(logoFrame: frame))
    }

    @Test func replayingWithoutALogoFrameStaysOnTheSplash() async {
        let state = LaunchSplashOverlayState()
        state.fadeOut()

        state.replayForPreviews()

        #expect(state.phase == .waiting)
        #expect(state.latestDestinationLogoFrame == nil)
    }
}
