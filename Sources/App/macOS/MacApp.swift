#if os(macOS)
import SwiftUI

@main
struct MacApp: App {
    @NSApplicationDelegateAdaptor(MacAppDelegate.self) private var appDelegate

    var body: some Scene {
        Window(Text(verbatim: "Home Assistant"), id: "main") {
            MacRootView()
        }
        .windowToolbarStyle(.unified)
    }
}
#endif
