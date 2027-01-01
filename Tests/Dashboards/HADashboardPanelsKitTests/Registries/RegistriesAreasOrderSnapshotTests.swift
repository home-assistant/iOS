#if os(iOS)
import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SnapshotTesting
import SwiftUI
import Testing
import UIKit

/// Draws the order of the floors and areas on the fixture host, in light and dark. Recorded as
/// the other pages are: on an iPhone 17 running iOS 27.2.
@Suite(.serialized)
@MainActor
struct RegistriesAreasOrderSnapshotTests {
    init() {
        OfflineURLProtocol.install
        HAThemeStore.current = nil
    }

    @Test func order() async {
        for style in [UIUserInterfaceStyle.light, .dark] {
            let host = DashboardRegistriesPreviewHost()
            let image = await PanelSnapshotRenderer.image(
                of: NavigationStack {
                    RegistriesAreasOrderPage(host: host)
                }
                .environmentObject(host.context)
                .environment(\.locale, Locale(identifier: "en_US"))
                .offlineImages(),
                style: style
            )
            assertSnapshot(
                of: image,
                as: .image(
                    precision: DashboardPanelsSnapshotTests.precision,
                    perceptualPrecision: DashboardPanelsSnapshotTests.perceptualPrecision,
                    scale: PanelSnapshotRenderer.scale
                ),
                named: "areas-order-\(style == .light ? "light" : "dark")"
            )
        }
    }

    /// The page starts from every floor and area the registries hold.
    @Test func theOrderIsWhatTheRegistryHolds() {
        let host = DashboardRegistriesPreviewHost()
        let hass = host.context.hass
        let order = RegistriesAreasOrder(floors: hass.floors, areas: hass.areas)
        #expect(order.areaOrder.count == hass.areas.count)
        #expect(order.floorOrder == hass.floors.map(\.floorId))
    }
}
#endif
