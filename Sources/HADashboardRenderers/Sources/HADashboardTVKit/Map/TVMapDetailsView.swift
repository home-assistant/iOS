#if os(tvOS)
import MapKit
import SwiftUI

/// A map over the whole screen. Going through the list of who and what is on it centres it on each, and
/// the buttons zoom it, move it or show everything again.
struct TVMapDetailsView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    @Environment(\.tvDashboardStrings) private var strings
    /// The place in the list the remote is on.
    @FocusState private var focusedPlace: String?
    @State private var camera = MapCameraPosition.automatic
    @State private var region: MKCoordinateRegion?
    /// Whether the remote moves the map. The button that says so keeps the focus meanwhile, being all there is
    /// to go to, and so has it still once it is done.
    @State private var isMoving = false
    /// The entity whose details are open over the map.
    @State private var openEntity: String?

    let places: [TVMapPlace]

    /// How much of the screen one press moves the map by.
    private static let moveShare = 0.25
    /// About how much is around someone the map is centred on, in metres.
    private static let closeUp: CLLocationDistance = 1500

    var body: some View {
        TVMapView(places: places, camera: $camera, markerSize: 84)
            .onMapCameraChange(frequency: .onEnd) { region = $0.region }
            .ignoresSafeArea()
            .overlay { movingFrame }
            .overlay {
                HStack(spacing: 0) {
                    list
                    // As tall as the screen, so that going right from any of the list finds them.
                    buttons
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                        .focusSection()
                }
                .ignoresSafeArea()
            }
            .entityDetails(of: $openEntity)
            .onChange(of: focusedPlace) { _, id in
                if let place = places.first(where: { $0.id == id }) {
                    centre(on: place)
                }
            }
            .background { TVDashboardBackground() }
    }

    // MARK: - Who and what is there

    private var list: some View {
        ScrollView {
            VStack(spacing: 22) {
                ForEach(places) { place in
                    Button {
                        openEntity = place.id
                    } label: {
                        HStack(spacing: 20) {
                            TVMapMarker(place: place, size: 68)
                            VStack(alignment: .leading, spacing: 4) {
                                TVCardText(text: place.name)
                                    .font(.system(size: 29, weight: .medium))
                                if !place.isZone, let entity = context.states.entity(place.id) {
                                    TVCardText(text: context.presenter.stateText(entity), isSecondary: true)
                                        .font(.system(size: 25))
                                }
                            }
                            .lineLimit(1)
                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, 24)
                        .frame(maxWidth: .infinity, minHeight: TVDashboardMetrics.rowHeight)
                    }
                    .buttonStyle(TVCardButtonStyle())
                    .focused($focusedPlace, equals: place.id)
                }
            }
            .padding(.leading, TVDashboardMetrics.horizontalMargin)
            .padding(.trailing, 40)
            .padding(.vertical, TVDashboardMetrics.verticalMargin)
        }
        .scrollClipDisabled()
        .frame(width: 540)
        .focusSection()
        .disabled(isMoving)
        .opacity(isMoving ? 0 : 1)
    }

    private func centre(on place: TVMapPlace) {
        let distance = max(Self.closeUp, (place.isZone ? place.radius ?? 0 : 0) * 5)
        withAnimation {
            camera = .region(MKCoordinateRegion(
                center: place.coordinate,
                latitudinalMeters: distance,
                longitudinalMeters: distance
            ))
        }
    }

    // MARK: - Moving it

    private var buttons: some View {
        HStack(spacing: 22) {
            button(isMoving ? .checkIcon : .arrowAllIcon, strings.moveMap) { isMoving.toggle() }
                .onMoveCommand(perform: isMoving ? move : nil)
                .onExitCommand(perform: isMoving ? { isMoving = false } : nil)
            Group {
                button(.minusIcon, strings.zoomOut) { zoom(by: 2) }
                button(.plusIcon, strings.zoomIn) { zoom(by: 0.5) }
                button(.imageFilterCenterFocusIcon, context.strings.mapResetFocus) {
                    withAnimation { camera = .automatic }
                }
            }
            .disabled(isMoving)
            .opacity(isMoving ? 0.3 : 1)
        }
        .padding(28)
        .background(theme.color(.card).opacity(0.85), in: Capsule())
        .padding(.horizontal, TVDashboardMetrics.horizontalMargin)
        .padding(.vertical, TVDashboardMetrics.verticalMargin)
    }

    private func button(
        _ icon: MaterialDesignIcons,
        _ label: String,
        action: @escaping () -> Void
    ) -> some View {
        TVRoundButton(icon: icon, label: label, size: 84, showsLabel: false, action: action)
    }

    /// Says that the remote moves the map, and how to stop.
    @ViewBuilder private var movingFrame: some View {
        if isMoving {
            RoundedRectangle(cornerRadius: 40, style: .continuous)
                .strokeBorder(.white, lineWidth: TVDashboardMetrics.borderWidth)
                .padding(20)
                .overlay(alignment: .bottom) {
                    Text(strings.moveMapHint)
                        .font(.system(size: 27, weight: .medium))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 30)
                        .padding(.vertical, 16)
                        .background(.black.opacity(0.7), in: Capsule())
                        .padding(60)
                }
                .ignoresSafeArea()
                .allowsHitTesting(false)
        }
    }

    private func move(_ direction: MoveCommandDirection) {
        guard let region, let moved = TVMapRegion.moved(region, towards: direction, by: Self.moveShare) else {
            return
        }
        self.region = moved
        withAnimation { camera = .region(moved) }
    }

    private func zoom(by factor: Double) {
        guard let region else {
            return
        }
        let zoomed = TVMapRegion.zoomed(region, by: factor)
        self.region = zoomed
        withAnimation { camera = .region(zoomed) }
    }
}
#endif
