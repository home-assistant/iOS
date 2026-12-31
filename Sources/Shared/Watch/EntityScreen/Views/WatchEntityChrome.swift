import Foundation

/// Who draws a screen's corner buttons.
public enum WatchEntityChrome {
    /// The system's bars, which the screen's host fills in. watchOS 10 and later.
    case system
    /// The screen itself, in the same places.
    case drawn
}
