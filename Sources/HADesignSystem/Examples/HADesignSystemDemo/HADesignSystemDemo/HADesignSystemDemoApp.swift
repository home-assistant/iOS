import SwiftUI

/// Browses every HADesignSystem component outside the Home Assistant app, in light, dark and a few
/// example themes.
@main
struct HADesignSystemDemoApp: App {
    var body: some Scene {
        WindowGroup {
            DemoRootView()
        }
    }
}
