import SwiftUI

/// Opens every built-in page of HADashboardPanels outside the Home Assistant app, on the
/// package's fixture host: no server is needed.
@main
struct HADashboardPanelsDemoApp: App {
    var body: some Scene {
        WindowGroup {
            DemoRootView()
        }
    }
}
