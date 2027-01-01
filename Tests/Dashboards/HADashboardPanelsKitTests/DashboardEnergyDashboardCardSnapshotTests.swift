#if os(iOS)
import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SnapshotTesting
import SwiftUI
import Testing
import UIKit

/// Draws energy cards as a dashboard places them, over the preview host's energy data: the date
/// selection on its card, and cards of the energy page over the period it selects, the fixture
/// day of `DashboardEnergyCardSnapshotTests`, in light and dark.
///
/// References were recorded on an iPhone 17 simulator running iOS 27.2. To record, set
/// `SNAPSHOT_TESTING_RECORD=all` in the environment of the `xcodebuild` call.
@MainActor
@Suite(.serialized)
struct DashboardEnergyDashboardCardSnapshotTests {
    private static let timeZone = TimeZone(identifier: DashboardPanelsPreviewFixtures.timeZone) ?? .gmt

    /// Noon of 1 June 2026, whose day the collection opens on.
    private static let now = DashboardPanelsPreviewFixtures.morning.start.addingTimeInterval(4 * 3600)

    init() {
        NSTimeZone.default = Self.timeZone
        HAThemeStore.current = nil
    }

    enum Card: String, CaseIterable {
        case dateSelection = "date-selection"
        case distribution
        case usageGraph = "usage-graph"
        case gauge
        case sankey

        var yaml: String {
            switch self {
            case .dateSelection: "type: energy-date-selection"
            case .distribution: "type: energy-distribution\ntitle: Home energy"
            case .usageGraph: "type: energy-usage-graph"
            case .gauge: "type: energy-self-sufficiency-gauge"
            case .sankey: "type: energy-sankey"
            }
        }
    }

    @Test(arguments: Card.allCases)
    func card(_ card: Card) async {
        guard case let .energy(energy) = DashboardPreviewFixtures.card(yaml: card.yaml).content else {
            Issue.record("\(card.rawValue) is not an energy card")
            return
        }
        let host = DashboardPanelsPreviewHost()
        let collection = DashboardEnergyCollection(timeZone: Self.timeZone, now: Self.now)
        let view = DashboardEnergyDashboardCard(card: energy, host: host, collection: collection)
            .padding(DesignSystem.Spaces.two)
            .frame(width: PanelSnapshotRenderer.phone.width)
            .frame(maxHeight: .infinity, alignment: .top)
            .background(FrontendColors.primaryBackgroundColor.color)
            // From the top of the window, not under a status bar a card has none of.
            .ignoresSafeArea()
            .environmentObject(host.context)
            .environment(\.locale, Locale(identifier: "en_US"))
            .environment(\.timeZone, Self.timeZone)
        for style in [UIUserInterfaceStyle.light, .dark] {
            let image = await PanelSnapshotRenderer.image(
                of: view,
                style: style,
                size: CGSize(width: PanelSnapshotRenderer.phone.width, height: card.height)
            )
            assertSnapshot(
                of: image,
                as: .image(
                    precision: DashboardPanelsSnapshotTests.precision,
                    perceptualPrecision: DashboardPanelsSnapshotTests.perceptualPrecision,
                    scale: PanelSnapshotRenderer.scale
                ),
                named: "\(card.rawValue)-\(style == .light ? "light" : "dark")"
            )
        }
    }
}

private extension DashboardEnergyDashboardCardSnapshotTests.Card {
    /// Room for the card, on a window a phone wide.
    var height: CGFloat {
        switch self {
        case .dateSelection: 160
        case .gauge: 260
        case .distribution, .usageGraph, .sankey: 480
        }
    }
}
#endif
