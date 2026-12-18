#if !os(watchOS)
import HAIconic
import MapKit
import SwiftUI

/// A map of where things are: a floating pin for each entity and a marker for each zone, with
/// the zone's radius and the selected entity's accuracy. The SwiftUI counterpart of the
/// frontend's `ha-map` as its map card drives it, on Apple's cartography.
///
/// It fits what it shows as the frontend's `fitMap` does (half the span again on every side, no
/// closer than street level, one point centred) until the user moves the map, and again on
/// Reset focus or when the selection is cleared.
@available(iOS 17.0, *)
public struct HAMap: View {
    private let places: [HAMapPlace]
    private let selectedID: String?
    private let bottomInset: CGFloat
    private let showsControls: Bool
    private let labels: Labels
    private let onSelect: (HAMapPlace) -> Void
    private let onDeselect: () -> Void

    @State private var position: MapCameraPosition = .automatic
    @State private var region: MKCoordinateRegion?
    @State private var size: CGSize = .zero
    /// A user's pan or zoom pauses fitting, as in the frontend.
    @State private var isFitPaused = false
    /// Set while the app moves the camera, so that the move is not taken for the user's.
    @State private var isMovingCamera = false

    /// What the map's buttons are called.
    public struct Labels {
        public let zoomIn: String
        public let zoomOut: String
        public let resetFocus: String

        public init(zoomIn: String = "Zoom in", zoomOut: String = "Zoom out", resetFocus: String = "Reset focus") {
            self.zoomIn = zoomIn
            self.zoomOut = zoomOut
            self.resetFocus = resetFocus
        }
    }

    /// - Parameters:
    ///   - selectedID: the place selected, drawn larger, with its point and accuracy, and
    ///     focused on.
    ///   - bottomInset: how much of the map's foot something covers, which fits leave free.
    ///   - showsControls: the zoom buttons and Reset focus of the map dashboard.
    ///   - onDeselect: a tap on the map away from any marker.
    public init(
        places: [HAMapPlace],
        selectedID: String? = nil,
        bottomInset: CGFloat = 0,
        showsControls: Bool = false,
        labels: Labels = Labels(),
        onSelect: @escaping (HAMapPlace) -> Void = { _ in },
        onDeselect: @escaping () -> Void = {}
    ) {
        self.places = places
        self.selectedID = selectedID
        self.bottomInset = bottomInset
        self.showsControls = showsControls
        self.labels = labels
        self.onSelect = onSelect
        self.onDeselect = onDeselect
    }

    public var body: some View {
        GeometryReader { proxy in
            Map(position: $position, interactionModes: [.pan, .zoom]) {
                ForEach(places.filter(\.isZone)) { zone in
                    let center = CLLocationCoordinate2D(latitude: zone.latitude, longitude: zone.longitude)
                    if zone.showsRadius || zone.id == selectedID, let radius = zone.radius, radius > 0 {
                        MapCircle(center: center, radius: radius)
                            .foregroundStyle(zone.color.opacity(0.2))
                            .stroke(zone.color, lineWidth: 3)
                    }
                    Annotation(zone.name, coordinate: center) {
                        Button {
                            onSelect(zone)
                        } label: {
                            HAMapZoneMarker(label: zone.label, icon: zone.icon, color: zone.color)
                        }
                        .buttonStyle(.plain)
                    }
                    .annotationTitles(.hidden)
                }
                ForEach(places.filter { !$0.isZone }) { place in
                    let point = CLLocationCoordinate2D(latitude: place.latitude, longitude: place.longitude)
                    let isSelected = place.id == selectedID
                    // Only the selected entity shows how far off it may be, as on the dashboard.
                    if isSelected, (place.radius ?? 2.5) > 0 {
                        MapCircle(center: point, radius: place.radius ?? 2.5)
                            .foregroundStyle(place.color.opacity(0.2))
                            .stroke((place.radius ?? 0) > 10 ? place.color : .clear, lineWidth: 3)
                    }
                    // The pin's point is the centre of its dot, 5 above its foot.
                    Annotation(place.name, coordinate: point, anchor: UnitPoint(x: 0.5, y: pinAnchor(isSelected))) {
                        Button {
                            onSelect(place)
                        } label: {
                            HAMapPin(label: place.label, isSelected: isSelected)
                        }
                        .buttonStyle(.plain)
                    }
                    .annotationTitles(.hidden)
                }
            }
            .mapStyle(.standard(pointsOfInterest: .excludingAll))
            .mapControls {
                MapScaleView()
            }
            .safeAreaPadding(.bottom, bottomInset)
            .onTapGesture {
                onDeselect()
            }
            .onMapCameraChange(frequency: .onEnd) { context in
                region = context.region
                if isMovingCamera {
                    isMovingCamera = false
                } else {
                    isFitPaused = true
                }
            }
            .overlay(alignment: .topTrailing) {
                if showsControls {
                    controls
                }
            }
            .onAppear {
                size = proxy.size
                fit(animated: false)
            }
            .onChange(of: proxy.size) { _, newSize in
                size = newSize
            }
        }
        .onChange(of: places) {
            if selectedID == nil, !isFitPaused {
                fit(animated: true)
            }
        }
        .onChange(of: bottomInset) {
            if let selectedID {
                focus(on: selectedID)
            } else if !isFitPaused {
                fit(animated: true)
            }
        }
        .onChange(of: selectedID) { _, selected in
            if let selected {
                focus(on: selected)
            } else {
                isFitPaused = false
                fit(animated: true)
            }
        }
    }

    // MARK: - Camera

    private func pinAnchor(_ isSelected: Bool) -> CGFloat {
        let height = (isSelected ? 60 : 48) + HAMapPin.below
        return (height - 5) / height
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
        let visible = CGSize(width: size.width, height: max(size.height - bottomInset, 1))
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
        guard let place = places.first(where: { $0.id == id }) else {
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
            let span = region?.span ?? MKCoordinateRegion(
                center: center,
                latitudinalMeters: metres(atZoom14: size.height, latitude: center.latitude),
                longitudinalMeters: metres(atZoom14: size.width, latitude: center.latitude)
            ).span
            move(to: MKCoordinateRegion(center: center, span: span), animated: true)
        }
    }

    private func move(to region: MKCoordinateRegion, animated: Bool) {
        isMovingCamera = true
        if animated {
            withAnimation(.easeInOut(duration: 0.4)) {
                position = .region(region)
            }
        } else {
            position = .region(region)
        }
    }

    private func zoom(by factor: Double) {
        guard let region else {
            return
        }
        let span = MKCoordinateSpan(
            latitudeDelta: min(region.span.latitudeDelta * factor, 170),
            longitudeDelta: min(region.span.longitudeDelta * factor, 360)
        )
        isFitPaused = true
        move(to: MKCoordinateRegion(center: region.center, span: span), animated: true)
        isFitPaused = true
    }

    // MARK: - Controls

    /// The zoom buttons, without a compass, and Reset focus under them.
    private var controls: some View {
        VStack(spacing: DesignSystem.Spaces.one) {
            VStack(spacing: .zero) {
                controlButton(.plusIcon, label: labels.zoomIn) { zoom(by: 0.5) }
                Rectangle().fill(Color.haDivider).frame(width: 29, height: 1)
                controlButton(.minusIcon, label: labels.zoomOut) { zoom(by: 2) }
            }
            .background(Color.haCardBackground, in: RoundedRectangle(cornerRadius: 4))
            .shadow(color: .black.opacity(0.1), radius: 2)
            Button {
                isFitPaused = false
                if let selectedID {
                    focus(on: selectedID)
                } else {
                    fit(animated: true)
                }
            } label: {
                MaterialDesignIconsImage(icon: .imageFilterCenterFocusIcon, size: 24)
                    .foregroundStyle(Color(uiColor: .label))
                    .frame(width: 48, height: 48)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(labels.resetFocus))
        }
        .padding(10)
    }

    private func controlButton(_ icon: MaterialDesignIcons, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            MaterialDesignIconsImage(icon: icon, size: 18)
                .foregroundStyle(Color(uiColor: .label))
                .frame(width: 29, height: 29)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(label))
    }
}

@available(iOS 17.0, *)
#Preview {
    HAMap(
        places: [
            HAMapPlace(
                id: "zone.home",
                name: "Home",
                label: "Ho",
                latitude: 52.3731,
                longitude: 4.8922,
                radius: 120,
                isZone: true,
                icon: .homeIcon
            ),
            HAMapPlace(id: "person.anne", name: "Anne", label: "A", latitude: 52.36, longitude: 4.9, radius: 30),
        ],
        selectedID: "person.anne",
        showsControls: true
    )
}

@available(iOS 17.0, *)
extension HAMap: FrontendComponent {
    public static var frontendComponentName: String { "ha-map" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
