import SwiftUI

/// An entity drawn as a picture, in practice a camera: the app's side of the frontend's
/// `hui-picture-entity-card`.
///
/// The picture is a still, fetched again every few seconds while the card is on screen, as the
/// frontend's card does. Tapping it opens the camera's details, where the live stream is.
struct DashboardPictureEntityCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    @State private var image: UIImage?
    /// What the picture was read from, or is being.
    @State private var shownSource: DashboardImageSource?

    private let card: HADashboardPictureEntityCard

    init(card: HADashboardPictureEntityCard, entity: DashboardEntityObservable) {
        self.card = card
        self.entity = entity
    }

    /// How often the frontend refreshes a camera's still.
    private static let refreshInterval: Duration = .seconds(10)

    var body: some View {
        let presenter = context.presenter
        let name = presenter.text(card.name, defaultParts: [], entityId: card.entity, entity: entity.entity)
            ?? presenter.name(entityId: card.entity, entity: entity.entity)
        let onTap = { context.run(
            card.tapAction,
            entityId: card.entity,
            fallback: .moreInfo(entityId: nil),
            doubleTap: card.doubleTapAction
        ) }
        Group {
            if let image {
                // In a grid the picture fills its frame and is cropped to it; elsewhere it keeps its shape.
                HAPictureEntityCard(
                    image: Image(uiImage: image),
                    name: card.showsName ? name : nil,
                    state: card.showsState ? entity.entity.map(presenter.stateText) : nil
                )
                .contentShape(Rectangle())
                .onTapGesture(perform: onTap)
                .haHoldAction(context.hold(card.holdAction, entityId: card.entity))
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(name)
                .accessibilityAddTraits(.isButton)
            } else {
                HATileCard(
                    icon: presenter.icon(entityId: card.entity, entity: entity.entity),
                    primary: name,
                    secondary: entity.entity.map(presenter.stateText),
                    vertical: true,
                    onTap: onTap,
                    showsIconBackground: false
                )
                .haHoldAction(context.hold(card.holdAction, entityId: card.entity))
            }
        }
        .task(id: source) {
            // Another's picture is not this one's.
            if shownSource != source {
                image = nil
                shownSource = source
            }
            guard let source else {
                return
            }
            while !Task.isCancelled {
                if let loaded = await context.loadImage(source), !Task.isCancelled {
                    image = loaded
                }
                try? await Task.sleep(for: Self.refreshInterval)
            }
        }
    }

    /// The card's own picture, a camera's, or the one the entity has.
    private var source: DashboardImageSource? {
        if let image = card.image {
            return .serverPath(image)
        }
        if let camera = card.cameraImage {
            return .camera(entityId: camera)
        }
        if DashboardEntityState.domain(of: card.entity) == Domain.camera.rawValue {
            return .camera(entityId: card.entity)
        }
        return (entity.entity?.attributes.dictionary["entity_picture"] as? String).map(DashboardImageSource.serverPath)
    }
}

#Preview {
    if let card = HADashboardPictureEntityCard(value: ["entity": "camera.front_door", "show_state": false]) {
        DashboardPictureEntityCardView(
            card: card,
            entity: DashboardPreviewFixtures.context.states.observable(for: "camera.front_door")
        )
        .frame(height: 120)
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
    }
}
