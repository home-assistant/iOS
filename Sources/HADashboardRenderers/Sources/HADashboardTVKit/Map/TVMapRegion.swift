#if os(tvOS)
import MapKit
import SwiftUI

/// The part of the world a map shows, moved and zoomed within what there is of it.
enum TVMapRegion {
    static func zoomed(_ region: MKCoordinateRegion, by factor: Double) -> MKCoordinateRegion {
        MKCoordinateRegion(center: region.center, span: MKCoordinateSpan(
            latitudeDelta: min(max(region.span.latitudeDelta * factor, minimumSpan), maximumLatitude * 2),
            longitudeDelta: min(max(region.span.longitudeDelta * factor, minimumSpan), 360)
        ))
    }

    /// - Parameter share: how much of what is shown it moves by.
    static func moved(
        _ region: MKCoordinateRegion,
        towards direction: MoveCommandDirection,
        by share: Double
    ) -> MKCoordinateRegion? {
        var center = region.center
        switch direction {
        case .up: center.latitude += region.span.latitudeDelta * share
        case .down: center.latitude -= region.span.latitudeDelta * share
        case .left: center.longitude -= region.span.longitudeDelta * share
        case .right: center.longitude += region.span.longitudeDelta * share
        @unknown default: return nil
        }
        center.latitude = min(max(center.latitude, -maximumLatitude), maximumLatitude)
        // Around the world, and on from the other side.
        if center.longitude > 180 {
            center.longitude -= 360
        } else if center.longitude < -180 {
            center.longitude += 360
        }
        return MKCoordinateRegion(center: center, span: region.span)
    }

    /// As far as Apple's map goes towards the poles.
    private static let maximumLatitude = 85.0
    /// A few houses.
    private static let minimumSpan = 0.0005
}
#endif
