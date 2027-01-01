#if os(iOS)
import CoreGraphics
@testable import HADashboardUIKit
import Testing

/// The room around the cards of a masonry view, with and without a theme's own margin.
struct HADashboardMasonryMetricsTests {
    private static func metrics(_ lengths: [String: Double], width: CGFloat) -> HADashboardMasonryMetrics {
        let metrics = HAThemeMetrics(lengths: lengths)
        let palette = HAThemePalette(id: "test", light: [:], dark: [:], lightMetrics: metrics, darkMetrics: metrics)
        return HADashboardMasonryMetrics(palette: palette, isDark: false, width: width)
    }

    @Test(arguments: [(402, 592), (834, 492)] as [(CGFloat, CGFloat)])
    func withoutAThemeEverythingIsEightApart(width: CGFloat, columnWidth: CGFloat) {
        let metrics = HADashboardMasonryMetrics(palette: nil, isDark: false, width: width)

        #expect(metrics.cardSpacing == 8)
        #expect(metrics.columnSpacing == 8)
        #expect([metrics.top, metrics.leading, metrics.bottom, metrics.trailing] == [8, 8, 8, 8])
        #expect(metrics.maximumColumnWidth == columnWidth)
    }

    /// Metro's `2px 1px`.
    @Test func aThemesMarginMovesTheCards() {
        let metrics = Self.metrics([
            "masonry-view-card-margin-top": 2,
            "masonry-view-card-margin-right": 1,
            "masonry-view-card-margin-bottom": 2,
            "masonry-view-card-margin-left": 1,
        ], width: 834)

        #expect(metrics.cardSpacing == 2)
        #expect(metrics.columnSpacing == 2)
        #expect([metrics.top, metrics.leading, metrics.bottom, metrics.trailing] == [6, 5, 2, 5])
        #expect(metrics.maximumColumnWidth == 498)
    }

    @Test func oneLengthIsForEverySide() {
        let metrics = Self.metrics(["masonry-view-card-margin": 10], width: 834)

        #expect(metrics.cardSpacing == 10)
        #expect(metrics.columnSpacing == 20)
    }

    /// As in the frontend, a phone has no room to give to a theme's side margins.
    @Test func aPhoneKeepsItsSides() {
        let metrics = Self.metrics(["masonry-view-card-margin": 20], width: 402)

        #expect(metrics.cardSpacing == 20)
        #expect(metrics.leading == 8)
        #expect(metrics.trailing == 8)
    }

    @Test func aNegativeMarginIsNone() {
        #expect(Self.metrics(["masonry-view-card-margin": -4], width: 834).cardSpacing == 0)
    }
}
#endif
