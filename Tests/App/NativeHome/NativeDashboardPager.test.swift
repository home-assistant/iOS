import HADashboardUIKit
@testable import HomeAssistant
import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// The pager of a dashboard's views against an app that is slow to go where a swipe went, or does
/// not go there.
///
/// `.sharedState`: draws in a window of its own.
@Suite(.sharedState)
@MainActor
struct NativeDashboardPagerTests {
    private static let views = [
        DashboardPreviewFixtures.overview,
        DashboardPreviewFixtures.view(atPath: "areas-living_room"),
        DashboardPreviewFixtures.view(atPath: "areas-attic"),
    ]
    private static let (one, two, three) = (views[0].id, views[1].id, views[2].id)

    /// The app the pager is in: where it is, and where it was asked to go.
    private final class Host: ObservableObject {
        @Published var selection = NativeDashboardPagerTests.one
        var asked: [String] = []
    }

    private struct Harness: View {
        @ObservedObject var host: Host
        let patience: Duration
        let views: [HADashboardView]
        let router: NativeHomeRouter

        var body: some View {
            NativeDashboardPager(
                router: router,
                views: views,
                selection: host.selection,
                dashboardBackground: nil,
                patience: patience,
                onSelect: { host.asked.append($0) }
            ) { view in
                Text(verbatim: view.id)
            }
            .environmentObject(DashboardPreviewFixtures.context)
        }
    }

    private func withPager(
        patience: Duration,
        _ body: (Host, UICollectionView, SwiftUIScreenDriver) async throws -> Void
    ) async throws {
        let host = Host()
        let driver = await SwiftUIScreenDriver.show(
            Harness(
                host: host,
                patience: patience,
                views: Self.views,
                router: NativeHomeRouter(context: DashboardPreviewFixtures.context)
            ),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer { driver.close() }
        let paging = driver.views(of: UICollectionView.self).first { $0.isPagingEnabled }
        let pager = try #require(paging)
        try await body(host, pager, driver)
    }

    private func swipe(_ pager: UICollectionView, toPage page: Int, in driver: SwiftUIScreenDriver) async {
        pager.delegate?.scrollViewWillBeginDragging?(pager)
        pager.contentOffset.x = pager.bounds.width * CGFloat(page)
        pager.delegate?.scrollViewDidEndDragging?(pager, willDecelerate: false)
        pager.delegate?.scrollViewDidEndDecelerating?(pager)
        await driver.settle()
    }

    private func page(of pager: UICollectionView) -> Int {
        Int((pager.contentOffset.x / pager.bounds.width).rounded())
    }

    /// There and back before the app has moved at all: it is asked to come back too, and the page
    /// does not follow it to where it only passes by.
    @Test func aSwipeBackBeforeTheAppHasMovedIsNotLost() async throws {
        try await withPager(patience: .seconds(600)) { host, pager, driver in
            await swipe(pager, toPage: 1, in: driver)
            await swipe(pager, toPage: 0, in: driver)
            #expect(host.asked == [Self.two, Self.one])

            host.selection = Self.two
            await driver.settle()
            #expect(page(of: pager) == 0)
            host.selection = Self.one
            await driver.settle()
            #expect(page(of: pager) == 0)

            // Nothing is awaited any more: the page follows the app again.
            host.selection = Self.three
            await #expect(driver.waitUntil { page(of: pager) == 2 })
            #expect(host.asked == [Self.two, Self.one])
        }
    }

    /// Taken elsewhere while it was asked for a swipe's page (by a link, say), the app is followed there.
    @Test func anAppThatGoesElsewhereIsFollowed() async throws {
        try await withPager(patience: .milliseconds(500)) { host, pager, driver in
            await swipe(pager, toPage: 1, in: driver)
            host.selection = Self.three

            await #expect(driver.waitUntil { page(of: pager) == 2 })
            #expect(host.asked == [Self.two])
        }
    }

    @Test func anAppThatStaysHasThePageComeBack() async throws {
        try await withPager(patience: .milliseconds(50)) { host, pager, driver in
            await swipe(pager, toPage: 1, in: driver)
            #expect(host.asked == [Self.two])

            await #expect(driver.waitUntil { page(of: pager) == 0 })
            #expect(host.selection == Self.one)
        }
    }
}
