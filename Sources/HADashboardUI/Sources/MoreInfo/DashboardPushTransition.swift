import Foundation

/// A screen pushed onto a stack slides in over a moment, and what it asked the server for can
/// arrive before it has. Drawing an answer for the first time is work enough to take the frames
/// of the slide, which then shows as a jump to the new screen rather than a push. So an answer
/// that comes early is kept until the screen is in place.
enum DashboardPushTransition {
    /// How long a pushed screen is given to arrive.
    static let duration: Duration = .milliseconds(450)

    /// What is left of the slide of a screen that started arriving at `start`.
    static func remaining(since start: ContinuousClock.Instant, now: ContinuousClock.Instant = .now) -> Duration {
        max(.zero, duration - start.duration(to: now))
    }

    /// Waits out what is left of the slide of a screen that started arriving at `start`.
    static func settle(since start: ContinuousClock.Instant) async {
        let remaining = remaining(since: start)
        if remaining > .zero {
            try? await Task.sleep(for: remaining)
        }
    }
}
