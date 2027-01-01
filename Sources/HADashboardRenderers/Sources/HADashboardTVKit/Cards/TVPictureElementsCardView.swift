#if os(tvOS)
import SwiftUI

/// The `picture-elements` card: a picture, a floor plan more often than not, with entities placed
/// over it where their style puts them. Each is a stop for the remote.
struct TVPictureElementsCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    /// Which elements show can depend on any entity, through their conditions.
    @ObservedObject private var states: DashboardStateStore
    @State private var picture: UIImage?
    @FocusState private var focused: HADashboardElement.ID?
    /// Where the last press left the remote.
    @State private var resting: HADashboardElement.ID?
    /// Where each element is on the picture.
    @State private var frames: [HADashboardElement.ID: CGRect] = [:]

    private let card: HADashboardPictureElementsCard
    private static let pictureSpace = "picture"
    /// How often a camera's frame is read again: the frontend's, for one that is not streaming.
    private static let cameraInterval: Duration = .seconds(10)

    init(card: HADashboardPictureElementsCard, states: DashboardStateStore) {
        self.card = card
        self.states = states
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            if let title = card.title, !title.isEmpty {
                TVCardText(text: title)
                    .font(.system(size: 31, weight: .semibold))
            }
            TVFittedPicture(
                picture: picture,
                aspectRatio: WebFrameAspectRatio.heightOverWidth(card.aspectRatio).map { 1 / $0 }
            )
            .background(theme.color(.card))
            // Before the elements, whose bubbles may leave the picture.
            .clipShape(
                RoundedRectangle(cornerRadius: TVDashboardMetrics.cornerRadius, style: .continuous)
            )
            .overlay {
                // On the picture and not on the card, which is wider than a tall picture.
                TVPictureElementsLayout {
                    ForEach(elements) { element in
                        TVPictureElementView(
                            element: element,
                            entity: states.observable(for: element.entity ?? ""),
                            imageEntity: states.observable(for: element.imageEntity ?? "")
                        )
                        .focused($focused, equals: element.id)
                        .onGeometryChange(for: CGRect.self) { geometry in
                            geometry.frame(in: .named(Self.pictureSpace))
                        } action: { frame in
                            frames[element.id] = frame
                        }
                        // Last: the layout does not see one that something else is put around.
                        .layoutValue(
                            key: TVPictureElementsLayout.Style.self,
                            value: PictureElementStyle(element.style)
                        )
                    }
                }
                .aspectRatio(pictureShape, contentMode: .fit)
                .coordinateSpace(.named(Self.pictureSpace))
                .onMoveCommand(perform: move)
            }
        }
        .focusSection()
        .onChange(of: focused) { previous, focused in
            if previous == nil {
                resting = focused
            }
        }
        .serverPicture(
            source,
            refreshedEvery: card.cameraImage == nil ? nil : Self.cameraInterval,
            into: $picture
        )
    }

    private func move(_ direction: MoveCommandDirection) {
        // Only those on the picture now: one that was hidden has left its frame behind.
        let shown = Set(elements.filter(\.isStop).map(\.id))
        // The system moves the focus before it says which way the press was: one that is not where the
        // last press left it has already gone to something straight ahead.
        guard focused == resting else {
            resting = focused
            return
        }
        guard let current = focused,
              let next = TVFocusMove.next(
                  from: current,
                  towards: direction,
                  among: frames.filter { shown.contains($0.key) }
              ) else {
            return
        }
        focused = next
        resting = next
    }

    private var elements: [HADashboardElement] {
        card.elements.visible(in: context.conditionContext(viewColumns: TVDashboardMetrics.viewColumns))
    }

    private var pictureShape: CGFloat {
        TVFittedPicture.shape(
            of: picture,
            aspectRatio: WebFrameAspectRatio.heightOverWidth(card.aspectRatio).map { 1 / $0 }
        )
    }

    private var source: DashboardImageSource? {
        PictureElementsImage.source(
            cameraImage: card.cameraImage,
            stateImage: card.stateImage,
            entity: card.entity.flatMap(states.entity),
            imageEntityId: card.imageEntity,
            imageEntity: card.imageEntity.flatMap(states.entity),
            image: (theme.isDark ? card.darkModeImage?.source : nil) ?? card.image?.source
        )
    }
}

#Preview {
    TVPictureElementsCardView(
        card: HADashboardPictureElementsCard(value: [
            "image": "/local/floorplan.png",
            "elements": [
                ["type": "state-icon", "entity": "light.ceiling", "style": ["top": "30%", "left": "25%"]],
                ["type": "state-label", "entity": "sensor.temperature", "style": ["top": "60%", "left": "70%"]],
            ],
        ]),
        states: TVDashboardPreviewFixtures.context.states
    )
    .padding(80)
    .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
