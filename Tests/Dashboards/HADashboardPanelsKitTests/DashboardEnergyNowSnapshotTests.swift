#if os(iOS)
import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SnapshotTesting
import SwiftUI
import Testing
import UIKit

/// Draws the energy dashboard's cards and badges of this moment over ``EnergyLiveFixtures``, in light and
/// dark. The power profile is of the fixture day of `DashboardEnergyCardSnapshotTests`, which does not reach
/// the present, so that its line ends where it does whatever the time is.
///
/// References were recorded on an iPhone 17 simulator running iOS 27.2. To record, set
/// `SNAPSHOT_TESTING_RECORD=all` in the environment of the `xcodebuild` call.
@MainActor
@Suite(.serialized)
struct DashboardEnergyNowSnapshotTests {
    enum Item: String, CaseIterable {
        case powerProfile = "power-profile"
        case powerProfileWithoutLegend = "power-profile-without-legend"
        case powerFlow = "power-flow"
        case waterFlow = "water-flow"
        case gasFlow = "gas-flow"
        case badges

        var card: EnergyCard? {
            switch self {
            case .powerProfile: .powerSourcesGraph(combine: nil, showsLegend: true)
            case .powerProfileWithoutLegend: .powerSourcesGraph(combine: true, showsLegend: false)
            case .powerFlow: .powerSankey(groupByFloorAndArea: false)
            case .waterFlow: .waterFlowSankey(groupByFloorAndArea: false)
            case .gasFlow: .gasFlowSankey(groupByFloorAndArea: false)
            case .badges: nil
            }
        }
    }

    private static let timeZone = TimeZone(identifier: DashboardPanelsPreviewFixtures.timeZone) ?? .gmt

    init() {
        NSTimeZone.default = Self.timeZone
        HAThemeStore.current = nil
    }

    @Test(arguments: Item.allCases)
    func now(_ item: Item) async {
        let context = EnergyLiveFixtures.context()
        let start = DashboardPanelsPreviewFixtures.morning.start.addingTimeInterval(-8 * 3600)
        let view = Group {
            if let card = item.card {
                DashboardEnergyCardView(
                    card: card,
                    preferences: EnergyLiveFixtures.preferences,
                    data: DashboardEnergyData(
                        changes: EnergyChanges(byStatistic: [:]),
                        compareChanges: nil,
                        metadata: [:],
                        info: EnergyInfo()
                    ),
                    range: EnergyDateRange(start: start, end: start.addingTimeInterval(86400)),
                    period: .hour,
                    combineFlag: nil,
                    isComparing: false,
                    currency: "EUR"
                )
            } else {
                DashboardEnergyBadges(
                    states: context.states,
                    badges: EnergyDashboardStrategy.view(.now, preferences: EnergyLiveFixtures.preferences).badges,
                    preferences: EnergyLiveFixtures.preferences
                )
            }
        }
        .padding(DesignSystem.Spaces.two)
        .frame(width: PanelSnapshotRenderer.phone.width)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(FrontendColors.primaryBackgroundColor.color)
        // From the top of the window, not under a status bar a card has none of.
        .ignoresSafeArea()
        .environmentObject(context)
        .environment(\.locale, Locale(identifier: "en_US"))
        .environment(\.timeZone, Self.timeZone)
        for style in [UIUserInterfaceStyle.light, .dark] {
            let image = await PanelSnapshotRenderer.image(
                of: view,
                style: style,
                size: CGSize(width: PanelSnapshotRenderer.phone.width, height: item == .badges ? 140 : 440)
            )
            assertSnapshot(
                of: image,
                as: .image(
                    precision: DashboardPanelsSnapshotTests.precision,
                    perceptualPrecision: DashboardPanelsSnapshotTests.perceptualPrecision,
                    scale: PanelSnapshotRenderer.scale
                ),
                named: "\(item.rawValue)-\(style == .light ? "light" : "dark")"
            )
        }
    }
}
#endif
