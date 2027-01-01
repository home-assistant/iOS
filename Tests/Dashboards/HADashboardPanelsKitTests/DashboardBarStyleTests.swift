@testable import HADashboardPanelsKit
import SwiftUI
import Testing

/// A screen of the native home shows the host's line under its title, and nothing where the host
/// has none, and leaves the leading edge of its bar to the host's buttons.
struct DashboardBarStyleTests {
    @Test func theHostHasNoLineUnlessItSaysSo() {
        #expect(EnvironmentValues().dashboardBarSubtitle == nil)
        #expect(DashboardBarStyle.subtitleText(nil).isEmpty)
    }

    @Test func theHostsLineIsWhatTheBarShows() {
        var environment = EnvironmentValues()
        environment.dashboardBarSubtitle = "Not connected"
        #expect(environment.dashboardBarSubtitle == "Not connected")
        #expect(DashboardBarStyle.subtitleText(environment.dashboardBarSubtitle) == "Not connected")
    }

    @Test func theLeadingEdgeIsTheTitlesUnlessTheHostSaysSo() {
        var environment = EnvironmentValues()
        #expect(!environment.dashboardBarHasLeadingItems)
        environment.dashboardBarHasLeadingItems = true
        #expect(environment.dashboardBarHasLeadingItems)
    }

    #if canImport(UIKit) && !os(watchOS) && !os(tvOS)
    /// A large title would push the buttons of the leading edge to the trailing one.
    @available(iOS 17.0, *)
    @MainActor
    @Test func buttonsAtTheLeadingEdgeMakeTheTitleTheStandardOne() async throws {
        let large = try await titleDisplayMode(hasLeadingItems: false)
        let centered = try await titleDisplayMode(hasLeadingItems: true)
        #expect(large == .inline)
        #expect(centered == .never)
    }

    /// How the bar of a screen in the style is told to show its title.
    @available(iOS 17.0, *)
    @MainActor
    private func titleDisplayMode(
        hasLeadingItems: Bool
    ) async throws -> UINavigationItem.LargeTitleDisplayMode {
        let host = UIHostingController(
            rootView: NavigationStack {
                Color.clear
                    .navigationTitle("Kitchen")
                    .dashboardBarStyle()
            }
            .environment(\.dashboardBarHasLeadingItems, hasLeadingItems)
        )
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.rootViewController = host
        window.isHidden = false
        defer { window.isHidden = true }
        window.layoutIfNeeded()

        var item: UINavigationItem?
        for _ in 0 ..< 100 where item?.title != "Kitchen" {
            try await Task.sleep(nanoseconds: 20_000_000)
            item = navigationController(in: host)?.topViewController?.navigationItem
        }
        return try #require(item).largeTitleDisplayMode
    }

    @MainActor
    private func navigationController(in controller: UIViewController) -> UINavigationController? {
        if let found = controller as? UINavigationController {
            return found
        }
        return controller.children.lazy.compactMap { navigationController(in: $0) }.first
    }
    #endif
}
