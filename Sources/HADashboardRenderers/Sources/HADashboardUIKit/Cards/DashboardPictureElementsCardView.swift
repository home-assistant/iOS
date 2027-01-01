import SwiftUI

/// The `picture-elements` card: a picture (a camera's still, a picture per state, an image entity's
/// or the card's own) with badges, icons, labels, buttons and pictures placed over it where their
/// style puts them, those of a `conditional` element while its conditions hold. The app's side of
/// the frontend's `hui-picture-elements-card`.
struct DashboardPictureElementsCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardViewColumns) private var viewColumns
    @Environment(\.colorScheme) private var colorScheme
    @ObservedObject private var states: DashboardStateStore
    private let card: HADashboardPictureElementsCard
    @State private var image: UIImage?

    /// How often the frontend refreshes a camera's still.
    private static let refreshInterval: Duration = .seconds(10)

    init(card: HADashboardPictureElementsCard, states: DashboardStateStore) {
        self.card = card
        self.states = states
    }

    var body: some View {
        let source = PictureElementsImage.source(
            cameraImage: card.cameraImage,
            stateImage: card.stateImage,
            entity: card.entity.flatMap(states.entity),
            imageEntityId: card.imageEntity,
            imageEntity: card.imageEntity.flatMap(states.entity),
            image: (colorScheme == .dark ? card.darkModeImage?.source : nil) ?? card.image?.source
        )
        HAPictureElements(
            title: card.title,
            aspectRatio: WebFrameAspectRatio.heightOverWidth(card.aspectRatio).map { 1 / $0 }
        ) {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .modify { picture in
                        if card.aspectRatio == nil {
                            picture.scaledToFit()
                        } else {
                            picture.scaledToFill()
                        }
                    }
            } else {
                // The picture's room while it loads: a 16:9 placeholder, as the frontend's.
                Color.haNeutralQuietFill
                    .aspectRatio(16 / 9, contentMode: .fit)
            }
        } elements: {
            ForEach(card.elements.visible(in: context.conditionContext(viewColumns: viewColumns))) { element in
                DashboardPictureElementView(element: element, states: states)
                    .haPictureElementPlacement(Self.placement(PictureElementStyle(element.style)))
            }
        }
        .task(id: source) {
            guard let source else {
                image = nil
                return
            }
            while !Task.isCancelled {
                if let loaded = await context.loadImage(source) {
                    image = loaded
                }
                guard case .camera = source else {
                    return
                }
                try? await Task.sleep(for: Self.refreshInterval)
            }
        }
    }

    static func placement(_ style: PictureElementStyle) -> HAPictureElementPlacement {
        HAPictureElementPlacement(
            left: style.left.map(length),
            top: style.top.map(length),
            anchor: UnitPoint(x: style.anchorX, y: style.anchorY),
            width: style.width.map(length)
        )
    }

    private static func length(_ length: PictureElementLength) -> HAPictureElementPlacement.Length {
        switch length {
        case let .fraction(fraction): .fraction(fraction)
        case let .points(points): .points(points)
        }
    }
}

#Preview {
    DashboardCardView(card: DashboardPreviewFixtures.card(yaml: """
    type: picture-elements
    image: /local/floorplan.png
    elements:
      - type: state-icon
        entity: light.ceiling
        style: {top: 30%, left: 25%}
      - type: state-label
        entity: sensor.living_room_temperature
        style: {top: 60%, left: 70%}
    """))
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
