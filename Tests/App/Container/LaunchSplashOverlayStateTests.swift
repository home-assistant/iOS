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

    // MARK: - Work that waits for the hand-off

    @Test func workRunsAtOnceWhenTheOverlayIsAlreadyGone() {
        let state = LaunchSplashOverlayState()
        state.fadeOut()
        state.finish()
        var runs = 0

        state.afterHandOff(timeout: .seconds(60)) { runs += 1 }

        #expect(runs == 1)
    }

    @Test func workWaitsForTheOverlayToGoAndRunsOnce() async {
        let state = LaunchSplashOverlayState()
        var runs = 0
        state.afterHandOff(timeout: .seconds(60)) { runs += 1 }
        #expect(runs == 0)

        state.fadeOut()
        try? await Task.sleep(for: .milliseconds(50))
        #expect(runs == 0)

        state.finish()
        let deadline = Date().addingTimeInterval(30)
        while runs == 0, Date() < deadline {
            try? await Task.sleep(for: .milliseconds(10))
        }
        #expect(runs == 1)
        // Finishing again, or the wait's own time running out later, does not run it twice.
        state.finish()
        try? await Task.sleep(for: .milliseconds(50))
        #expect(runs == 1)
    }

    @Test func workRunsWhenItsTimeIsUpThoughTheOverlayNeverGoes() async {
        let state = LaunchSplashOverlayState()
        var runs = 0
        state.afterHandOff(timeout: .milliseconds(50)) { runs += 1 }
        #expect(runs == 0)

        let deadline = Date().addingTimeInterval(30)
        while runs == 0, Date() < deadline {
            try? await Task.sleep(for: .milliseconds(10))
        }
        #expect(runs == 1)
        #expect(state.phase == .waiting)

        // The overlay going afterwards finds nothing left to run.
        state.fadeOut()
        state.finish()
        try? await Task.sleep(for: .milliseconds(50))
        #expect(runs == 1)
    }
}
