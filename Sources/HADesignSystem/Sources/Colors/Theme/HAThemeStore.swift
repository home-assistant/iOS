import Foundation
import os

/// The theme the app is drawn in, for colours to resolve through wherever they are drawn.
///
/// SwiftUI does not pass a trait bridged from its environment to a UIKit colour when it resolves
/// one, so a colour cannot find the theme of where it is drawn: it reads this. Whoever sets it
/// redraws what it themes (the native home rebuilds its tree when the theme changes).
///
/// A colour resolves on whatever thread draws it, so the palette is behind a lock.
public enum HAThemeStore {
    private static let palette = OSAllocatedUnfairLock<HAThemePalette?>(initialState: nil)

    /// `nil` draws the frontend's defaults.
    public static var current: HAThemePalette? {
        get { palette.withLock { $0 } }
        set { palette.withLock { $0 = newValue } }
    }
}
