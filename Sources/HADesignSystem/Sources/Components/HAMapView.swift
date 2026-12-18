#if !os(watchOS)
import MapKit
import SwiftUI

/// MapKit's map under ``HAMap``, with its markers as annotation views MapKit moves itself: see
/// ``HAMapCoordinator``.
struct HAMapView: UIViewRepresentable {
    let places: [HAMapPlace]
    let selectedID: String?
    /// What covers the map's edges (the bars, a sheet), which fits leave free.
    let insets: UIEdgeInsets
    /// Moves on each Reset focus.
    let resetRequests: Int
    let onSelect: (HAMapPlace) -> Void
    let onDeselect: () -> Void

    func makeCoordinator() -> HAMapCoordinator {
        HAMapCoordinator()
    }

    func makeUIView(context: Context) -> MKMapView {
        let mapView = LayoutReportingMapView()
        mapView.pointOfInterestFilter = .excludingAll
        mapView.isRotateEnabled = false
        mapView.isPitchEnabled = false
        mapView.showsCompass = false
        mapView.showsScale = true
        let coordinator = context.coordinator
        mapView.onLayout = { [weak coordinator] in
            coordinator?.didLayout()
        }
        coordinator.attach(to: mapView)
        return mapView
    }

    func updateUIView(_ mapView: MKMapView, context: Context) {
        let coordinator = context.coordinator
        coordinator.onSelect = onSelect
        coordinator.onDeselect = onDeselect
        coordinator.update(
            places: places,
            selectedID: selectedID,
            insets: insets,
            colorScheme: context.environment.colorScheme,
            resetRequests: resetRequests
        )
    }

    /// A map that says when it has been laid out, for the first fit to have a size to fit into.
    private final class LayoutReportingMapView: MKMapView {
        var onLayout: () -> Void = {}

        override func layoutSubviews() {
            super.layoutSubviews()
            onLayout()
        }
    }
}
#endif
