#if os(iOS)
import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI
import Testing

/// Draws the picture at the top of an area's page, in light and dark. An area without one is
/// drawn with the other pages of the registries.
@Suite(.serialized)
@MainActor
struct RegistriesAreaPictureSnapshotTests {
    init() {
        RegistriesSnapshot.prepare()
    }

    @Test func areaWithPicture() async {
        let host = DashboardRegistriesPreviewHost(context: Self.context())
        await RegistriesSnapshot.assert(
            NavigationStack {
                RegistriesAreaPage(host: host, areaId: "living_room")
            }
            .environmentObject(host.context),
            suite: "RegistriesAreaPictureSnapshotTests",
            named: "area-picture"
        )
    }

    /// The preview home, whose living room has a picture.
    private static func context() -> DashboardContext {
        var hass = DashboardConfigPreviewFixtures.context.hass
        hass.areas = hass.areas.map { area in
            guard area.areaId == "living_room" else {
                return area
            }
            return DashboardArea(
                areaId: area.areaId,
                name: area.name,
                icon: area.icon,
                floorId: area.floorId,
                picture: "/api/image/serve/living_room/512x512",
                temperatureEntityId: area.temperatureEntityId,
                humidityEntityId: area.humidityEntityId
            )
        }
        let context = DashboardContext(
            hass: hass,
            states: DashboardConfigPreviewFixtures.context.states,
            describer: DashboardPreviewFixtures.describer
        )
        let picture = RegistriesPreviewFixtures.picture.pngData()
        context.loadImageData = { _ in picture }
        return context
    }
}
#endif
