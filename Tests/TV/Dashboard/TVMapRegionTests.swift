#if os(tvOS)
@testable import HADashboardTVKit
import MapKit
import SwiftUI
import Testing

struct TVMapRegionTests {
    private func region(_ latitude: Double, _ longitude: Double, span: Double = 4) -> MKCoordinateRegion {
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: latitude, longitude: longitude),
            span: MKCoordinateSpan(latitudeDelta: span, longitudeDelta: span)
        )
    }

    @Test(arguments: [
        (MoveCommandDirection.up, 53.0, 5.0), (.down, 51, 5), (.left, 52, 4), (.right, 52, 6),
    ])
    func movesByAShareOfWhatIsShown(direction: MoveCommandDirection, latitude: Double, longitude: Double) {
        let moved = TVMapRegion.moved(region(52, 5), towards: direction, by: 0.25)
        #expect(moved?.center.latitude == latitude)
        #expect(moved?.center.longitude == longitude)
    }

    @Test func goesAroundTheWorldAndStopsAtThePoles() {
        #expect(TVMapRegion.moved(region(0, 179.5), towards: .right, by: 0.25)?.center.longitude == -179.5)
        #expect(TVMapRegion.moved(region(84.5, 0), towards: .up, by: 0.25)?.center.latitude == 85)
    }

    @Test func zoomsWithinWhatThereIs() {
        #expect(TVMapRegion.zoomed(region(52, 5), by: 0.5).span.latitudeDelta == 2)
        #expect(TVMapRegion.zoomed(region(52, 5, span: 150), by: 2).span.latitudeDelta == 170)
        #expect(TVMapRegion.zoomed(region(52, 5, span: 0.0006), by: 0.5).span.latitudeDelta == 0.0005)
    }
}
#endif
