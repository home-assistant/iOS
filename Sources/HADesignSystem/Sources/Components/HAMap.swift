#if !os(watchOS)
import HAIconic
import MapKit
import SwiftUI

/// A map of where things are: a marker for each entity, with its initials in a ring of its
/// colour, and a circle for each zone. The SwiftUI counterpart of the frontend's `ha-map`, fitted
/// to what it shows as the frontend's `auto-fit` does.
@available(iOS 17.0, *)
public struct HAMap: View {
    private let places: [HAMapPlace]
    private let onSelect: (HAMapPlace) -> Void

    /// The ring around a marker.
    private static var markerSize: CGFloat { 40 }

    public init(places: [HAMapPlace], onSelect: @escaping (HAMapPlace) -> Void = { _ in }) {
        self.places = places
        self.onSelect = onSelect
    }

    public var body: some View {
        Map(initialPosition: .automatic) {
            ForEach(places) { place in
                let coordinate = CLLocationCoordinate2D(latitude: place.latitude, longitude: place.longitude)
                if let radius = place.radius, radius > 0 {
                    MapCircle(center: coordinate, radius: radius)
                        .foregroundStyle(place.color.opacity(place.isPassive ? 0.08 : 0.18))
                        .stroke(place.color.opacity(place.isPassive ? 0.4 : 0.8), lineWidth: 1.5)
                }
                if place.isZone {
                    Annotation(place.name, coordinate: coordinate) {
                        MaterialDesignIconsImage(icon: .mapMarkerRadiusIcon, size: 22)
                            .foregroundStyle(place.color.opacity(place.isPassive ? 0.5 : 1))
                    }
                } else {
                    Annotation(place.name, coordinate: coordinate) {
                        Button {
                            onSelect(place)
                        } label: {
                            Text(place.label)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(Color(uiColor: .label))
                                .frame(width: Self.markerSize, height: Self.markerSize)
                                .background(Color.haCardBackground, in: Circle())
                                .overlay {
                                    Circle().strokeBorder(place.color, lineWidth: 2.5)
                                }
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(place.name)
                    }
                }
            }
        }
        .mapControls {
            MapCompass()
            MapScaleView()
        }
    }
}

@available(iOS 17.0, *)
#Preview {
    HAMap(places: [
        HAMapPlace(
            id: "zone.home",
            name: "Home",
            label: "Home",
            latitude: 52.3731,
            longitude: 4.8922,
            radius: 120,
            isZone: true,
            color: .orange
        ),
        HAMapPlace(id: "person.anne", name: "Anne", label: "A", latitude: 52.36, longitude: 4.9, radius: 30),
    ])
}

@available(iOS 17.0, *)
extension HAMap: FrontendComponent {
    public static var frontendComponentName: String { "ha-map" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
