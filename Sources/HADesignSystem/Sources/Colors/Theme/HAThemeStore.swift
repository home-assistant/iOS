import Foundation

/// The theme the app is drawn in, for colours to resolve through wherever they are drawn.
///
/// SwiftUI does not pass a trait bridged from its environment to a UIKit colour when it resolves
/// one, so a colour cannot find the theme of where it is drawn: it reads this. Whoever sets it
/// redraws what it themes (the native home rebuilds its tree when the theme changes).
public enum HAThemeStore {
    /// `nil` draws the frontend's defaults.
    public nonisolated(unsafe) static var current: HAThemePalette?
}
