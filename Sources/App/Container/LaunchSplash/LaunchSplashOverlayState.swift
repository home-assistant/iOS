import Foundation
import SwiftUI

/// Drives `LaunchSplashOverlayView`, the SwiftUI copy of the launch screen shown above the main window
/// content at cold launch. The first screen with a Home Assistant logo (stand-by, onboarding welcome)
/// reports its logo frame through `launchSplashLogoAnchor()`, which starts the hero transition; screens
/// without a logo call `fadeOut()` so the overlay never blocks them.
@MainActor
final class LaunchSplashOverlayState: ObservableObject {
    enum Phase: Equatable {
        /// Showing the static splash copy, waiting for the first screen to report its logo.
        case waiting
        /// Morphing the splash logo into the destination logo frame (global coordinates).
        case matching(logoFrame: CGRect)
        /// Fading the whole overlay out; keeps the matched frame so the logo doesn't jump.
        case fadingOut(logoFrame: CGRect?)
        /// The overlay is gone; terminal for the rest of the app session.
        case finished
    }

    static let shared = LaunchSplashOverlayState()

    @Published private(set) var phase: Phase

    /// Last frame reported by a destination logo, kept so previews can replay the transition.
    private(set) var latestDestinationLogoFrame: CGRect?

    /// What waits for the hand-off to be over before it takes the main thread.
    private var handOffWork: [(id: UUID, work: @MainActor () -> Void)] = []

    init() {
        // macOS has no system launch screen to bridge from, so the fake splash is disabled on Catalyst
        // by starting already `.finished`: the overlay renders nothing and every phase consumer
        // (server-pill fade-in, logo anchors) behaves as if the launch hand-off already completed.
        #if targetEnvironment(macCatalyst) || os(macOS)
        self.phase = .finished
        #else
        self.phase = .waiting
        #endif
    }

    /// Called by `launchSplashLogoAnchor()` whenever a destination logo lays out. The first report starts
    /// the hero transition; re-layout while the hero runs retargets it; anything later is a no-op.
    func registerDestinationLogoFrame(_ frame: CGRect) {
        guard frame.width > 0, frame.height > 0 else { return }
        latestDestinationLogoFrame = frame
        switch phase {
        case .waiting, .matching:
            phase = .matching(logoFrame: frame)
        case .fadingOut, .finished:
            break
        }
    }

    /// Fades the overlay without a hero transition — used by screens that have no logo to match and by
    /// the overlay's fail-safe timeout. Keeps the matched frame when the hero already ran.
    func fadeOut() {
        switch phase {
        case .waiting:
            phase = .fadingOut(logoFrame: nil)
        case let .matching(logoFrame):
            phase = .fadingOut(logoFrame: logoFrame)
        case .fadingOut, .finished:
            break
        }
    }

    /// Removes the overlay once the fade completed.
    func finish() {
        guard case .fadingOut = phase else { return }
        phase = .finished
        // One turn later, once the overlay's removal has been drawn.
        Task { [weak self] in
            self?.runHandOffWork()
        }
    }

    /// Runs work that would hold the main thread once the launch screen has handed over, so that it
    /// does not make the fade stutter: at once when the overlay is already gone, right after it
    /// goes otherwise, and after `timeout` at the latest, since a launch that shows no window
    /// (CarPlay alone, say) never ends the overlay.
    func afterHandOff(timeout: Duration, _ work: @escaping @MainActor () -> Void) {
        guard phase != .finished else {
            work()
            return
        }
        let id = UUID()
        handOffWork.append((id, work))
        Task { [weak self] in
            try? await Task.sleep(for: timeout)
            self?.runHandOffWork(id: id)
        }
    }

    /// Runs the work that was waiting for the hand-off: all of it, or the one whose time is up.
    private func runHandOffWork(id: UUID? = nil) {
        let due = handOffWork.filter { id == nil || $0.id == id }
        handOffWork.removeAll { id == nil || $0.id == id }
        for waiting in due {
            waiting.work()
        }
    }

    /// Replays the whole splash → hero → fade sequence, holding on the splash briefly so the transition
    /// is watchable. Only meant for Xcode previews.
    func replayForPreviews() {
        phase = .waiting
        guard let frame = latestDestinationLogoFrame else { return }
        Task {
            try? await Task.sleep(for: .milliseconds(600))
            registerDestinationLogoFrame(frame)
        }
    }
}
