import Combine
import HADesignSystem

/// The appearance and theme the demo draws in.
///
/// A themed colour resolves through `HAThemeStore.current` wherever SwiftUI does not hand it the
/// environment's palette, so the store is set before the views that read it are rebuilt, the way
/// the Home Assistant app does when a server's theme changes.
@MainActor
final class DemoThemeSettings: ObservableObject {
    @Published var appearance: DemoAppearance = .system

    @Published var theme: DemoTheme = .standard {
        willSet {
            HAThemeStore.current = newValue.palette
        }
    }
}
