import SwiftUI

/// Browses the preview home's dashboard, drawn by HADashboardUI outside the Home Assistant app:
/// no server is needed.
@main
struct HADashboardUIDemoApp: App {
    var body: some Scene {
        WindowGroup {
            DemoRootView()
        }
    }
}
