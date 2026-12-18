import HAIconic
import SwiftUI

@main
struct HAIconicDemoApp: App {
    init() {
        // The glyphs are characters of the bundled font, which has to be registered before anything draws.
        MaterialDesignIcons.register()
    }

    var body: some Scene {
        WindowGroup {
            DemoHomeView()
        }
    }
}
