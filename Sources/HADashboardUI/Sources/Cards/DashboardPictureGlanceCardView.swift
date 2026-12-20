import SwiftUI

/// A picture glance card: a picture (a camera's still, a picture per state, an image entity's or the
/// card's own) with its title and a row of entities over its foot, each a button that opens its
/// details or does what its tap is set to. The app's side of the frontend's `hui-picture-glance-card`.
struct DashboardPictureGlanceCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var states: DashboardStateStore
    private let card: HADashboardPictureGlanceCard
    @State private var image: UIImage?

    /// How often the frontend refreshes a camera's still.
    private static let refreshInterval: Duration = .seconds(10)

    init(card: HADashboardPictureGlanceCard, states: DashboardStateStore) {
        self.card = card
        self.states = states
    }

    var body: some View {
        let presenter = context.presenter
        let entity = card.entity.flatMap(states.entity)
        let source = PictureGlanceImage.source(
            of: card,
            entity: entity,
            imageEntity: card.imageEntity.flatMap(states.entity)
        )
        HAPictureGlanceCard(
            image: image.map(Image.init(uiImage:)) ?? Image(systemSymbol: .photo),
            aspectRatio: 1 / (WebFrameAspectRatio.heightOverWidth(card.aspectRatio) ?? 9.0 / 16.0),
            title: card.title,
            items: card.entities.map { row in
                let state = states.entity(row.entity)
                return HAGlanceItem(
                    id: row.entity,
                    name: presenter.text(row.name, defaultParts: [], entityId: row.entity, entity: state)
                        ?? presenter.name(entityId: row.entity, entity: state),
                    icon: presenter.icon(entityId: row.entity, entity: state, override: row.icon),
                    color: presenter.color(entity: state),
                    state: row.showsState ?? card.showsState ?? true ? state.map(presenter.stateText) : nil
                )
            }
        ) { item in
            let row = card.entities.first { $0.entity == item.id }
            context.run(
                row?.tapAction,
                entityId: item.id,
                fallback: .moreInfo(entityId: nil),
                doubleTap: row?.doubleTapAction
            )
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
}

#Preview {
    DashboardPictureGlanceCardView(
        card: HADashboardPictureGlanceCard(value: [
            "camera_image": "camera.front_door",
            "title": "Front door",
            "entities": ["light.ceiling", "lock.front_door"],
        ]),
        states: DashboardPreviewFixtures.context.states
    )
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
