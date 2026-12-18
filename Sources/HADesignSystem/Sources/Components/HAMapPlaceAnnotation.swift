#if !os(watchOS)
import MapKit

/// A place of ``HAMap`` as MapKit holds it: moved by changing its coordinate, which MapKit
/// observes.
final class HAMapPlaceAnnotation: NSObject, MKAnnotation {
    var place: HAMapPlace
    @objc dynamic var coordinate: CLLocationCoordinate2D

    var title: String? {
        place.name
    }

    init(place: HAMapPlace) {
        self.place = place
        self.coordinate = CLLocationCoordinate2D(latitude: place.latitude, longitude: place.longitude)
    }
}
#endif
