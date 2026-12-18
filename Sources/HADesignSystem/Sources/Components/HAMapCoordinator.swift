#if !os(watchOS)
import MapKit
import SwiftUI

/// What ``HAMap`` does with MapKit: keeps its annotations and circles in step with the places, and
/// moves the camera as the frontend's map card does.
///
/// Each marker is an annotation view holding a picture of the design system's marker, drawn once.
/// MapKit moves those for free as the map moves, where a SwiftUI annotation is a view of its own
/// that SwiftUI updates on every frame: with many zones, that made moving the map stutter.
///
/// It fits what it shows as the frontend's `fitMap` does (half the span again on every side, no
/// closer than street level, one point centred) until the user moves the map, and again on
/// Reset focus or when the selection is cleared.
@MainActor
final class HAMapCoordinator: NSObject, MKMapViewDelegate, UIGestureRecognizerDelegate {
    private enum Constants {
        static let reuseIdentifier = "place"
        /// Room around a marker's picture for its shadows.
        static let shadowMargin: CGFloat = 4
        /// From a pin's foot up to its point, the centre of its dot.
        static let pinPointAboveFoot: CGFloat = 5
        /// The accuracy an entity is drawn with when it reports none.
        static let defaultAccuracy: Double = 2.5
    }

    var onSelect: (HAMapPlace) -> Void = { _ in }
    var onDeselect: () -> Void = {}

    private weak var mapView: MKMapView?
    private var places: [HAMapPlace] = []
    private var selectedID: String?
    private var insets = UIEdgeInsets.zero
    private var colorScheme: ColorScheme = .light
    private var resetRequests = 0
    private var annotations: [String: HAMapPlaceAnnotation] = [:]
    private var images: [String: UIImage] = [:]
    /// How each circle on the map is drawn.
    private var circleStyles: [ObjectIdentifier: (color: UIColor, stroke: UIColor?)] = [:]
    /// A user's pan or zoom pauses fitting, as in the frontend.
    private var isFitPaused = false
    private var hasFitted = false

    func attach(to mapView: MKMapView) {
        self.mapView = mapView
        mapView.delegate = self
        let tap = UITapGestureRecognizer(target: self, action: #selector(didTapMap))
        tap.delegate = self
        mapView.addGestureRecognizer(tap)
    }

    /// Takes what the map shows now, and moves the camera where that calls for it.
    func update(
        places: [HAMapPlace],
        selectedID: String?,
        insets: UIEdgeInsets,
        colorScheme: ColorScheme,
        resetRequests: Int
    ) {
        let previous = (
            fitKeys: self.places.map(\.fitKey),
            selectedID: self.selectedID,
            insets: self.insets,
            resetRequests: self.resetRequests
        )
        let schemeChanged = colorScheme != self.colorScheme
        if schemeChanged {
            images = [:]
        }
        self.places = places
        self.selectedID = selectedID
        self.insets = insets
        self.colorScheme = colorScheme
        self.resetRequests = resetRequests
        syncAnnotations(redrawingAll: schemeChanged || previous.selectedID != selectedID)
        syncCircles()

        guard hasFitted else {
            return
        }
        if resetRequests != previous.resetRequests {
            isFitPaused = false
            refocus()
        } else if selectedID != previous.selectedID {
            if let selectedID {
                focus(on: selectedID)
            } else {
                isFitPaused = false
                fit(animated: true)
            }
        } else if insets != previous.insets {
            if let selectedID {
                focus(on: selectedID)
            } else if !isFitPaused {
                fit(animated: true)
            }
        } else if places.map(\.fitKey) != previous.fitKeys, selectedID == nil, !isFitPaused {
            fit(animated: true)
        }
    }

    /// The map has a size: the first fit, now that there is something to fit into.
    func didLayout() {
        guard !hasFitted, let mapView, mapView.bounds.width > 0, mapView.bounds.height > 0 else {
            return
        }
        hasFitted = true
        refocus(animated: false)
    }

    private func refocus(animated: Bool = true) {
        if let selectedID {
            focus(on: selectedID)
        } else {
            fit(animated: animated)
        }
    }

    // MARK: - Annotations

    private func syncAnnotations(redrawingAll: Bool) {
        guard let mapView else {
            return
        }
        let ids = Set(places.map(\.id))
        let gone = annotations.filter { !ids.contains($0.key) }
        mapView.removeAnnotations(Array(gone.values))
        gone.keys.forEach { annotations[$0] = nil }

        var added: [HAMapPlaceAnnotation] = []
        for place in places {
            if let annotation = annotations[place.id] {
                let looksDifferent = redrawingAll || annotation.place.label != place.label
                    || annotation.place.icon != place.icon
                annotation.place = place
                let coordinate = CLLocationCoordinate2D(latitude: place.latitude, longitude: place.longitude)
                if coordinate.latitude != annotation.coordinate.latitude
                    || coordinate.longitude != annotation.coordinate.longitude {
                    annotation.coordinate = coordinate
                }
                if looksDifferent, let view = mapView.view(for: annotation) {
                    configure(view, for: place)
                }
            } else {
                let annotation = HAMapPlaceAnnotation(place: place)
                annotations[place.id] = annotation
                added.append(annotation)
            }
        }
        mapView.addAnnotations(added)
    }

    func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
        guard let annotation = annotation as? HAMapPlaceAnnotation else {
            return nil
        }
        let view = mapView.dequeueReusableAnnotationView(withIdentifier: Constants.reuseIdentifier)
            ?? MKAnnotationView(annotation: annotation, reuseIdentifier: Constants.reuseIdentifier)
        view.annotation = annotation
        configure(view, for: annotation.place)
        return view
    }

    private func configure(_ view: MKAnnotationView, for place: HAMapPlace) {
        let isSelected = place.id == selectedID
        let image = image(for: place, isSelected: isSelected)
        view.image = image
        view.canShowCallout = false
        // Every marker shows, however close they are, as on the frontend's map.
        view.displayPriority = .required
        // Entities over zones, and the selected one over the rest.
        view.zPriority = isSelected ? .max : MKAnnotationViewZPriority(rawValue: place.isZone ? 0 : 500)
        if place.isZone {
            view.centerOffset = .zero
        } else {
            // The pin's point is the centre of its dot, 5 above its foot.
            let point = image.size.height - Constants.shadowMargin - Constants.pinPointAboveFoot
            view.centerOffset = CGPoint(x: 0, y: image.size.height / 2 - point)
        }
        view.isAccessibilityElement = true
        view.accessibilityLabel = place.name
        view.accessibilityTraits = .button
    }

    /// A picture of the place's marker, drawn once for each look it has.
    private func image(for place: HAMapPlace, isSelected: Bool) -> UIImage {
        let key = [
            place.id,
            place.label,
            place.icon.map { String(describing: $0) } ?? "",
            isSelected ? "selected" : "",
        ].joined(separator: "|")
        if let image = images[key] {
            return image
        }
        let marker = Group {
            if place.isZone {
                HAMapZoneMarker(label: place.label, icon: place.icon, color: place.color)
            } else {
                HAMapPin(label: place.label, isSelected: isSelected)
            }
        }
        .padding(Constants.shadowMargin)
        .environment(\.colorScheme, colorScheme)
        let renderer = ImageRenderer(content: marker)
        renderer.scale = mapView?.traitCollection.displayScale ?? 3
        let image = renderer.uiImage ?? UIImage()
        images[key] = image
        return image
    }

    func mapView(_ mapView: MKMapView, didSelect annotation: MKAnnotation) {
        mapView.deselectAnnotation(annotation, animated: false)
        if let annotation = annotation as? HAMapPlaceAnnotation {
            onSelect(annotation.place)
        }
    }

    // MARK: - Circles

    /// Zones' radii where they are shown, and the selected entity's accuracy.
    private func syncCircles() {
        guard let mapView else {
            return
        }
        mapView.removeOverlays(mapView.overlays)
        circleStyles = [:]
        var circles: [MKCircle] = []
        for place in places {
            let center = CLLocationCoordinate2D(latitude: place.latitude, longitude: place.longitude)
            let isSelected = place.id == selectedID
            let color = UIColor(place.color).resolvedColor(with: mapView.traitCollection)
            if place.isZone {
                guard place.showsRadius || isSelected, let radius = place.radius, radius > 0 else {
                    continue
                }
                let circle = MKCircle(center: center, radius: radius)
                circleStyles[ObjectIdentifier(circle)] = (color, color)
                circles.append(circle)
            } else if isSelected {
                let radius = place.radius ?? Constants.defaultAccuracy
                guard radius > 0 else {
                    continue
                }
                let circle = MKCircle(center: center, radius: radius)
                circleStyles[ObjectIdentifier(circle)] = (color, (place.radius ?? 0) > 10 ? color : nil)
                circles.append(circle)
            }
        }
        mapView.addOverlays(circles, level: .aboveRoads)
    }

    func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
        guard let circle = overlay as? MKCircle, let style = circleStyles[ObjectIdentifier(circle)] else {
            return MKOverlayRenderer(overlay: overlay)
        }
        let renderer = MKCircleRenderer(circle: circle)
        renderer.fillColor = style.color.withAlphaComponent(0.2)
        renderer.strokeColor = style.stroke
        renderer.lineWidth = style.stroke == nil ? 0 : 3
        return renderer
    }

    // MARK: - Taps and moves

    /// A tap on the map away from any marker.
    @objc private func didTapMap() {
        onDeselect()
    }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        var view = touch.view
        while let current = view {
            if current is MKAnnotationView {
                return false
            }
            view = current.superview
        }
        return true
    }

    func gestureRecognizer(
        _ gestureRecognizer: UIGestureRecognizer,
        shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer
    ) -> Bool {
        true
    }

    func mapView(_ mapView: MKMapView, regionWillChangeAnimated animated: Bool) {
        // The user's pan or pinch pauses fitting as soon as it starts.
        let recognizers = (mapView.gestureRecognizers ?? [])
            + mapView.subviews.flatMap { $0.gestureRecognizers ?? [] }
        if recognizers.contains(where: { [.began, .changed].contains($0.state) && !($0 is UITapGestureRecognizer) }) {
            isFitPaused = true
        }
    }

    // MARK: - Camera

    /// What of the map is not covered by the bars or a sheet.
    private var visibleSize: CGSize {
        let bounds = mapView?.bounds.size ?? .zero
        return CGSize(
            width: max(bounds.width - insets.left - insets.right, 1),
            height: max(bounds.height - insets.top - insets.bottom, 1)
        )
    }

    /// The span, in metres, the frontend's zoom level 14 shows across a length of the view.
    private func metres(atZoom14 points: CGFloat, latitude: Double) -> Double {
        // A 256-point Leaflet tile covers 156 543 m × cos(latitude) at zoom 0.
        156_543.03 * cos(latitude * .pi / 180) / pow(2, 14) * Double(max(points, 1))
    }

    /// `fitMap`: the entities (or, with none, the zones), half their span again on every side,
    /// and never closer than zoom 14; one point is centred at 14.
    private func fit(animated: Bool) {
        let entities = places.filter { !$0.isZone }
        let points = (entities.isEmpty ? places : entities).map {
            CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude)
        }
        guard !points.isEmpty else {
            return
        }
        let latitudes = points.map(\.latitude), longitudes = points.map(\.longitude)
        let minLat = latitudes.min() ?? 0, maxLat = latitudes.max() ?? 0
        let minLon = longitudes.min() ?? 0, maxLon = longitudes.max() ?? 0
        let center = CLLocationCoordinate2D(latitude: (minLat + maxLat) / 2, longitude: (minLon + maxLon) / 2)
        let visible = visibleSize
        let closest = MKCoordinateRegion(
            center: center,
            latitudinalMeters: metres(atZoom14: visible.height, latitude: center.latitude),
            longitudinalMeters: metres(atZoom14: visible.width, latitude: center.latitude)
        )
        let padded = MKCoordinateSpan(
            latitudeDelta: min((maxLat - minLat) * 2, 170),
            longitudeDelta: min((maxLon - minLon) * 2, 360)
        )
        let span = MKCoordinateSpan(
            latitudeDelta: max(padded.latitudeDelta, closest.span.latitudeDelta),
            longitudeDelta: max(padded.longitudeDelta, closest.span.longitudeDelta)
        )
        move(to: MKCoordinateRegion(center: center, span: span), animated: animated)
    }

    /// `_focusEntity`: a zone with its whole radius in view, an entity centred no farther out
    /// than the map already is.
    private func focus(on id: String) {
        guard let place = places.first(where: { $0.id == id }), let mapView else {
            return
        }
        isFitPaused = true
        let center = CLLocationCoordinate2D(latitude: place.latitude, longitude: place.longitude)
        if place.isZone {
            let diameter = (place.radius ?? 100) * 2 * 1.4
            move(
                to: MKCoordinateRegion(center: center, latitudinalMeters: diameter, longitudinalMeters: diameter),
                animated: true
            )
        } else {
            // Centred in what is not covered, as close as the map already is.
            let bounds = mapView.bounds.size
            let visible = visibleSize
            let current = mapView.visibleMapRect.size
            let width = current.width * visible.width / max(bounds.width, 1)
            let height = current.height * visible.height / max(bounds.height, 1)
            let point = MKMapPoint(center)
            mapView.setVisibleMapRect(
                MKMapRect(x: point.x - width / 2, y: point.y - height / 2, width: width, height: height),
                edgePadding: insets,
                animated: true
            )
        }
    }

    /// Shows a region in what of the map is not covered.
    private func move(to region: MKCoordinateRegion, animated: Bool) {
        guard let mapView else {
            return
        }
        let corner1 = MKMapPoint(CLLocationCoordinate2D(
            latitude: min(region.center.latitude + region.span.latitudeDelta / 2, 85),
            longitude: region.center.longitude - region.span.longitudeDelta / 2
        ))
        let corner2 = MKMapPoint(CLLocationCoordinate2D(
            latitude: max(region.center.latitude - region.span.latitudeDelta / 2, -85),
            longitude: region.center.longitude + region.span.longitudeDelta / 2
        ))
        let rect = MKMapRect(
            x: min(corner1.x, corner2.x),
            y: min(corner1.y, corner2.y),
            width: abs(corner1.x - corner2.x),
            height: abs(corner1.y - corner2.y)
        )
        mapView.setVisibleMapRect(rect, edgePadding: insets, animated: animated)
    }
}
#endif
