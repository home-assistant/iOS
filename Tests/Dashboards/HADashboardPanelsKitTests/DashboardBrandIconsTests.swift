@testable import HADashboardPanelsKit
import HADashboardRuntimeKit
import Testing
import UIKit

// swiftformat:disable hoistAwait hoistTry

@MainActor
struct DashboardBrandIconsTests {
    private static let png = UIGraphicsImageRenderer(size: CGSize(width: 2, height: 2)).pngData { context in
        context.fill(CGRect(x: 0, y: 0, width: 2, height: 2))
    }

    @Test func iconsComeFromTheServerInTheVersionForTheBackground() {
        #expect(
            DashboardBrandIcons.serverPath(of: "shelly", isDark: false)
                == "/api/brands/integration/shelly/icon.png"
        )
        #expect(
            DashboardBrandIcons.serverPath(of: "shelly", isDark: true)
                == "/api/brands/integration/shelly/dark_icon.png"
        )
        #expect(
            DashboardBrandIcons.publicURL(of: "apple", isDark: false)?.absoluteString
                == "https://brands.home-assistant.io/brands/apple/icon.png"
        )
    }

    @Test func anIconIsAskedForOnce() async {
        var asked: [DashboardImageSource] = []
        let icons = DashboardBrandIcons { source in
            asked.append(source)
            return Self.png
        }
        #expect(icons.cachedIcon(of: "shelly", isDark: false) == nil)
        #expect(await icons.icon(of: "shelly", isDark: false) != nil)
        #expect(await icons.icon(of: "shelly", isDark: false) != nil)
        #expect(icons.cachedIcon(of: "shelly", isDark: false) != nil)
        #expect(icons.cachedIcon(of: "shelly", isDark: true) == nil)
        #expect(asked == [.serverPath("/api/brands/integration/shelly/icon.png")])
    }

    @Test func aServerWithoutTheIconGivesNone() async {
        let icons = DashboardBrandIcons { _ in nil }
        #expect(await icons.icon(of: "shelly", isDark: false) == nil)
        #expect(icons.cachedIcon(of: "shelly", isDark: false) == nil)
    }
}
