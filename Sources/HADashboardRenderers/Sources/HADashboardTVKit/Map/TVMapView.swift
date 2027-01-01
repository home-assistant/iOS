#if os(tvOS)
import MapKit
import SwiftUI

/// The places of a map card on Apple's map: zones as circles, and everything else as a marker.
struct TVMapView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme

    let places: [TVMapPlace]
    @Binding var camera: MapCameraPosition
    var markerSize: CGFloat = 64

    var body: some View {
        // The remote moves it through the buttons beside it: a map that takes the remote's presses for
        // itself is one there is no way out of.
        Map(position: $camera, interactionModes: []) {
            ForEach(places) { place in
                if place.isZone {
                    MapCircle(center: place.coordinate, radius: place.radius ?? 100)
                        .foregroundStyle(place.color.opacity(0.18))
                        .stroke(place.color, lineWidth: 3)
                }
                Annotation(place.name, coordinate: place.coordinate, anchor: .center) {
                    // The map draws its markers in views of their own, which get nothing of what is around it.
                    TVMapMarker(place: place, size: place.isZone ? markerSize * 0.75 : markerSize)
                        .environmentObject(context)
                }
                .annotationTitles(.hidden)
            }
        }
        .mapStyle(.standard(pointsOfInterest: .excludingAll))
        .environment(\.colorScheme, theme.isDark ? .dark : .light)
        .allowsHitTesting(false)
    }
}
#endif
