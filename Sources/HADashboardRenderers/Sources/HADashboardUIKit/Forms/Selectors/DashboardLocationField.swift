import SwiftUI

/// A place, picked on a map or typed: `ha-selector-location`. While there is none it shows where
/// Home Assistant is, as the frontend does, and nothing is written until the user changes it.
struct DashboardLocationField: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardFormShowsMap) private var showsMap
    let request: DashboardSelectorRequest
    let options: HADashboardLocationSelector

    var body: some View {
        let strings = context.strings.form
        HALocationInput(
            label: request.markedLabel,
            value: Binding(
                get: { HALocation(value: request.value, selector: options, home: home) },
                set: { request.$value.wrappedValue = $0.value(changing: request.value) }
            ),
            helper: request.helper,
            icon: options.icon.map { MaterialDesignIcons(serversideValueNamed: $0, fallback: .mapMarkerIcon) },
            showsRadius: options.hasRadius,
            isRadiusReadOnly: options.isRadiusReadOnly,
            showsMap: showsMap,
            isDisabled: request.isDisabled,
            labels: HALocationInput.Labels(
                latitude: strings.latitude,
                longitude: strings.longitude,
                radius: strings.radius,
                meters: strings.meters
            )
        )
    }

    /// Where Home Assistant is: its home zone.
    private var home: HALocation? {
        context.states.entity("zone.home").map { zone in
            HALocation(
                latitude: zone.attributes.dictionary["latitude"] as? Double,
                longitude: zone.attributes.dictionary["longitude"] as? Double
            )
        }
    }
}

#Preview {
    DashboardLocationField(
        request: DashboardSelectorRequest(
            selector: .location(HADashboardLocationSelector(hasRadius: true)),
            value: .constant(["latitude": 52.3731, "longitude": 4.8922, "radius": 150]),
            label: "Location"
        ),
        options: HADashboardLocationSelector(hasRadius: true)
    )
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
