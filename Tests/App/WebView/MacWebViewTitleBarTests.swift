@testable import HomeAssistant
@testable import Shared
import SwiftUI
import Testing
import UIKit

/// The Mac title bar is hosted by an invisible view controller; on iPhone and iPad it stays an inert,
/// see-through placeholder that never takes a touch away from the frontend underneath.
@MainActor
struct MacWebViewTitleBarTests {
    @Test func theTitleBarHostIsInvisibleAndLetsTouchesThrough() async throws {
        let driver = await SwiftUIScreenDriver.show(
            MacWebViewTitleBar(server: .loopback(), webViewController: nil)
                .frame(width: 100, height: 100),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer { driver.close() }

        let titleBarHost = try #require(driver.host.children.first {
            String(describing: type(of: $0)).contains("MacWebViewTitleBarViewController")
        })
        #expect(titleBarHost.view.window === driver.window)
        #expect(!titleBarHost.view.isUserInteractionEnabled)
        #expect(titleBarHost.view.backgroundColor == .clear)
    }
}
