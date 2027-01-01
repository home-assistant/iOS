#if os(iOS)
import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SnapshotTesting
import SwiftUI
import Testing
import UIKit

/// Draws the energy dashboard's cards over one fixed day of the fixture statistics, hour by hour,
/// in light and dark: the cards the energy page shows, without the page's period selector, which
/// writes the day the test runs on.
///
/// References were recorded on an iPhone 17 simulator running iOS 27.2, the one CI pins in
/// `fastlane/lanes/testing.rb`. Other devices and OS versions draw text and charts slightly differently, so
/// re-record on that pair. To record, set
/// `SNAPSHOT_TESTING_RECORD=all` in the test scheme's environment (or pass `record: .all` below),
/// run the tests once, and run them again without it to confirm the new references.
@MainActor
struct DashboardEnergyCardSnapshotTests {
    /// The width a card takes on a phone, between the page's margins.
    private static let width: CGFloat = 386

    private static let timeZone = TimeZone(identifier: DashboardPanelsPreviewFixtures.timeZone) ?? .gmt

    /// 1 June 2026, midnight to midnight, in the fixture server's zone.
    private static let day: EnergyDateRange = {
        let start = DashboardPanelsPreviewFixtures.morning.start.addingTimeInterval(-8 * 3600)
        return EnergyDateRange(start: start, end: start.addingTimeInterval(86400))
    }()

    private static var data: DashboardEnergyData {
        let preferences = DashboardPanelsPreviewFixtures.energyPreferences
        let info = EnergyInfo()
        let statistics = preferences.referencedStatistics(info: info)
        return DashboardEnergyData(
            changes: DashboardPanelsPreviewFixtures.energyChanges(
                of: statistics,
                from: day.start,
                to: day.end,
                step: .hour
            ),
            compareChanges: nil,
            metadata: DashboardPanelsPreviewFixtures.energyMetadata,
            info: info
        )
    }

    init() {
        NSTimeZone.default = Self.timeZone
        HAThemeStore.current = nil
    }

    @Test(arguments: DashboardEnergySnapshotCard.allCases)
    func card(_ card: DashboardEnergySnapshotCard) {
        let view = DashboardEnergyCardView(
            card: card.card,
            preferences: DashboardPanelsPreviewFixtures.energyPreferences,
            data: Self.data,
            range: Self.day,
            period: .hour,
            combineFlag: nil,
            isComparing: card.isComparing,
            currency: "EUR"
        )
        .padding(DesignSystem.Spaces.one)
        .frame(width: Self.width)
        .background(FrontendColors.primaryBackgroundColor.color)
        .environmentObject(DashboardPanelsPreviewFixtures.context)
        .environment(\.locale, Locale(identifier: "en_US"))
        .environment(\.timeZone, Self.timeZone)

        for style in [UIUserInterfaceStyle.light, .dark] {
            assertSnapshot(
                of: view,
                as: .image(
                    precision: DashboardPanelsSnapshotTests.precision,
                    perceptualPrecision: DashboardPanelsSnapshotTests.perceptualPrecision,
                    layout: .sizeThatFits,
                    traits: UITraitCollection(traitsFrom: [
                        UITraitCollection(userInterfaceStyle: style),
                        UITraitCollection(displayScale: PanelSnapshotRenderer.scale),
                    ])
                ),
                named: "\(card.rawValue)-\(style == .light ? "light" : "dark")"
            )
        }
    }
}
#endif
