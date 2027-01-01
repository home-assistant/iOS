#if os(tvOS)
import MapKit
import SwiftUI

/// The `map` card: where people, things and zones are. Selecting it opens the map over the whole screen.
struct TVMapCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    @Environment(\.tvIsPanel) private var isPanel
    @State private var places: [TVMapPlace] = []
    @State private var camera = MapCameraPosition.automatic
    @State private var isOpen = false

    /// Not observed: the places are worked out again when the states move, and the map is only drawn again
    /// when one of them did.
    private let states: DashboardStateStore
    private let card: HADashboardMapCard

    private static let defaultHeightOverWidth: CGFloat = 0.55

    init(card: HADashboardMapCard, states: DashboardStateStore) {
        self.card = card
        self.states = states
    }

    var body: some View {
        Button {
            isOpen = true
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                if let title = card.title, !title.isEmpty {
                    TVCardText(text: title)
                        .font(.system(size: 31, weight: .semibold))
                        .padding(28)
                }
                Color.clear
                    .modifier(MapShape(heightOverWidth: isPanel ? nil : heightOverWidth))
                    .overlay { TVMapView(places: places, camera: $camera) }
                    .clipped()
            }
        }
        .buttonStyle(TVCardButtonStyle(focus: .border))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityAddTraits(.isButton)
        .onReceive(states.$revision) { _ in
            refresh()
        }
        .fullScreenCover(isPresented: $isOpen) {
            TVMapDetailsView(places: TVMapPlace.listed(places))
                .environmentObject(context)
                .environment(\.dashboardTheme, theme)
        }
    }

    private var heightOverWidth: CGFloat {
        WebFrameAspectRatio.heightOverWidth(card.aspectRatio) ?? Self.defaultHeightOverWidth
    }

    private func refresh() {
        let found = MapRules.places(for: card, entities: Array(states.all), presenter: context.presenter)
            .map { TVMapPlace($0, card: card, theme: theme) }
        if found != places {
            places = found
        }
    }

    private var accessibilityLabel: String {
        // The zones of a map with nothing else on it.
        let others = places.filter { !$0.isZone }
        return ([card.title].compactMap { $0 } + (others.isEmpty ? places : others).map(\.name))
            .joined(separator: ", ")
    }
}

/// The shape a map is drawn in: the card's, never taller than the screen, or as much of the screen as
/// there is.
private struct MapShape: ViewModifier {
    let heightOverWidth: CGFloat?

    func body(content: Content) -> some View {
        if let heightOverWidth {
            content
                .aspectRatio(1 / heightOverWidth, contentMode: .fit)
                .frame(maxWidth: .infinity, maxHeight: TVDashboardMetrics.maximumPictureHeight)
        } else {
            content.frame(height: TVDashboardMetrics.maximumPictureHeight)
        }
    }
}

#Preview {
    TVMapCardView(
        card: HADashboardMapCard(value: ["entities": ["zone.home"]]),
        states: TVDashboardPreviewFixtures.context.states
    )
    .padding(80)
    .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
