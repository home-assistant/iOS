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
        let source = PictureGlanceImage.source(
            of: card,
            entity: card.entity.flatMap(states.entity),
            imageEntity: card.imageEntity.flatMap(states.entity)
        )
        HAPictureGlanceCard(
            image: image.map(Image.init(uiImage:)) ?? Image(systemSymbol: .photo),
            aspectRatio: WebFrameAspectRatio.heightOverWidth(card.aspectRatio).map { 1 / $0 },
            title: card.title,
            items: card.entities.filter { !card.switches($0) }.map(item(for:)),
            toggleItems: card.entities.filter(card.switches).map(item(for:)),
            onTapItem: { item in
                guard let row = row(of: item) else {
                    return
                }
                context.run(
                    row.tapAction,
                    entityId: row.entity,
                    fallback: card.switches(row) ? .toggle : .moreInfo(entityId: nil),
                    doubleTap: row.doubleTapAction
                )
            },
            onHoldItem: { item in
                row(of: item).flatMap {
                    context.hold($0.holdAction ?? .moreInfo(entityId: nil), entityId: $0.entity)
                }
            }
        )
        .modify { picture in
            if card.pictureActs {
                picture
                    .contentShape(Rectangle())
                    .onTapGesture {
                        context.run(
                            card.tapAction,
                            entityId: card.pictureEntity,
                            fallback: .moreInfo(entityId: nil),
                            doubleTap: card.doubleTapAction
                        )
                    }
            } else {
                picture
            }
        }
        .haHoldAction(context.hold(card.holdAction, entityId: card.pictureEntity))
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

    private func row(of item: HAPictureGlanceItem) -> HADashboardPictureGlanceEntity? {
        card.entities.first { $0.entity == item.id }
    }

    private func item(for row: HADashboardPictureGlanceEntity) -> HAPictureGlanceItem {
        let presenter = context.presenter
        guard let state = states.entity(row.entity) else {
            return HAPictureGlanceItem(
                id: row.entity,
                label: "\(row.entity) : \(context.strings.entityNotFound)",
                icon: .alertIcon,
                isDisabled: true
            )
        }
        let name = presenter.text(row.name, defaultParts: [], entityId: row.entity, entity: state)
            ?? presenter.name(entityId: row.entity, entity: state)
        let stateText = presenter.stateText(state)
        let reading = row.attribute.map {
            EntityAttributeText.text($0, of: state, prefix: row.prefix, suffix: row.suffix) ?? ""
        } ?? stateText
        return HAPictureGlanceItem(
            id: row.entity,
            label: "\(name) : \(stateText)",
            icon: presenter.icon(entityId: row.entity, entity: state, override: row.icon),
            isActive: presenter.isActive(state),
            state: row.showsState ?? card.showsState ?? false ? reading : nil,
            isDisabled: row.tapAction.map { !$0.isActionable } ?? false
        )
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
