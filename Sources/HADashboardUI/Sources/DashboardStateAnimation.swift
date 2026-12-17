import SwiftUI

/// How a dashboard moves to what the server now says: a value that rolls to its new figure, a
/// colour that turns, a tile that grows, a card that comes or goes while its neighbours make
/// room. One animation for all of them, so that a change that touches several moves as one.
enum DashboardStateAnimation {
    /// The animation a change of states is drawn with, or `nil` for a change that should just
    /// be there.
    ///
    /// - Parameters:
    ///   - isFirstStates: the states are the first the dashboard has: it is drawn as it is, not
    ///     animated in from nothing.
    ///   - reducesMotion: the user asked the system for less motion, which leaves a short fade.
    static func animation(isFirstStates: Bool, reducesMotion: Bool) -> Animation? {
        if isFirstStates {
            return nil
        }
        return reducesMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.35, dampingFraction: 0.86)
    }
}
