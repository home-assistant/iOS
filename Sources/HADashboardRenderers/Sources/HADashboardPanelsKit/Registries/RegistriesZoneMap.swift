import HADashboardUIKit
import SwiftUI

/// Where a zone being edited is, and how wide: the map of the frontend's location selector, drawn
/// from the form's numbers as they are typed.
struct RegistriesZoneMap: View {
    @Environment(\.haRadii) private var radii
    @Environment(\.registriesShowsZoneMap) private var showsMap
    let name: String
    let icon: String?
    let data: [String: HADashboardValue]

    var body: some View {
        // The design system's map needs iOS 17; before it the numbers stand alone.
        if #available(iOS 17.0, *), showsMap {
            map
        }
    }

    @available(iOS 17.0, *)
    private var map: some View {
        HAMap(places: [
            HAMapPlace(
                id: "zone",
                name: name,
                label: String(name.prefix(1)),
                latitude: data["latitude"]?.doubleValue ?? 0,
                longitude: data["longitude"]?.doubleValue ?? 0,
                radius: data["radius"]?.doubleValue,
                isZone: true,
                isPassive: data["passive"]?.boolValue ?? false,
                icon: icon.map { MaterialDesignIcons(serversideValueNamed: $0, fallback: .mapMarkerRadiusIcon) }
                    ?? .mapMarkerRadiusIcon
            ),
        ])
        .frame(height: 240)
        .clipShape(RoundedRectangle(cornerRadius: radii(DesignSystem.CornerRadius.two)))
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        // From edge to edge of its row, in a form that is a list.
        .listRowInsets(EdgeInsets())
    }
}

#Preview {
    RegistriesZoneMap(
        name: "Office",
        icon: "mdi:briefcase",
        data: ["latitude": 52.37, "longitude": 4.89, "radius": 150]
    )
    .padding()
}
