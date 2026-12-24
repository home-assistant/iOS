import Shared
import SwiftUI

@main
struct HomeAssistantTVApp: App {
    @StateObject private var session = TVSession()

    init() {
        MaterialDesignIcons.register()
    }

    var body: some Scene {
        WindowGroup {
            TVRootView()
                .environmentObject(session)
        }
    }
}
