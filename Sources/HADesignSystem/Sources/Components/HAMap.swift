#if !os(watchOS)
import HAIconic
import MapKit
import SwiftUI

/// A map of where things are: a floating pin for each entity and a marker for each zone, with
/// the zone's radius and the selected entity's accuracy. The SwiftUI counterpart of the
/// frontend's `ha-map` as its map card drives it, on Apple's cartography.
///
/// It fits what it shows as the frontend's `fitMap` does until the user moves the map, and again
/// on Reset focus or when the selection is cleared (see ``HAMapCoordinator``). It is zoomed by
/// pinching, as maps are on iOS, so it has no zoom buttons.
///
/// It goes edge to edge; what covers it (the bars, a sheet) is its safe area and `bottomInset`,
/// which the fits leave free.
@available(iOS 17.0, *)
public struct HAMap: View {
    private let places: [HAMapPlace]
    private let selectedID: String?
    private let bottomInset: CGFloat
    private let showsControls: Bool
    private let labels: Labels
    private let onSelect: (HAMapPlace) -> Void
    private let onDeselect: () -> Void

    /// Moves on each Reset focus.
    @State private var resetRequests = 0

    /// What the map's button is called.
    public struct Labels {
        public let resetFocus: String

        public init(resetFocus: String = "Reset focus") {
            self.resetFocus = resetFocus
        }
    }

    /// - Parameters:
    ///   - selectedID: the place selected, drawn larger, with its point and accuracy, and
    ///     focused on.
    ///   - bottomInset: how much of the map's foot something covers, which fits leave free.
    ///   - showsControls: the map dashboard's Reset focus button.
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
            HAMapView(
                places: places,
                selectedID: selectedID,
                insets: UIEdgeInsets(
                    top: proxy.safeAreaInsets.top,
                    left: proxy.safeAreaInsets.leading,
                    bottom: proxy.safeAreaInsets.bottom + bottomInset,
                    right: proxy.safeAreaInsets.trailing
                ),
                resetRequests: resetRequests,
                onSelect: onSelect,
                onDeselect: onDeselect
            )
            .ignoresSafeArea()
        }
        .overlay(alignment: .topTrailing) {
            if showsControls {
                controls
            }
        }
    }

    /// Reset focus, floating in the corner as the system's map controls do.
    @ViewBuilder
    private var controls: some View {
        let button = Button {
            resetRequests += 1
        } label: {
            MaterialDesignIconsImage(icon: .imageFilterCenterFocusIcon, size: 24)
                .frame(width: 32, height: 32)
        }
        .tint(Color(uiColor: .label))
        .accessibilityLabel(Text(labels.resetFocus))
        Group {
            if #available(iOS 26.0, *) {
                button
                    .buttonStyle(.glass)
                    .buttonBorderShape(.circle)
            } else {
                button
                    .buttonStyle(.bordered)
                    .buttonBorderShape(.circle)
            }
        }
        .padding(DesignSystem.Spaces.two)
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
