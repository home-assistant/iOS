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
        let onTap = { context.run(card.tapAction, entityId: card.entity, fallback: .moreInfo(entityId: nil)) }
        Group {
            if let image {
                // The frame comes from the grid; the picture fills it and is cropped to it.
                Color.clear
                    .overlay {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                    }
                    .clipShape(RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.oneAndHalf))
                    .overlay(alignment: .bottomLeading) {
                        if card.showsName || card.showsState {
                            Text(
                                [
                                    card.showsName ? name : nil,
                                    card.showsState ? entity.entity.map(presenter.stateText) : nil,
                                ]
                                .compactMap { $0 }
                                .joined(separator: DashboardEntityPresenter.separator)
                            )
                            .font(DesignSystem.Font.footnote.weight(.medium))
                            .foregroundStyle(.white)
                            .padding(.horizontal, DesignSystem.Spaces.one)
                            .padding(.vertical, DesignSystem.Spaces.half)
                            .background(.black.opacity(0.5), in: Capsule())
                            .padding(DesignSystem.Spaces.one)
                        }
                    }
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
        .frame(minHeight: HADashboardGrid.sectionRowHeight * 2)
        .task(id: card.entity) {
            let source: DashboardImageSource = card.image.map(DashboardImageSource.serverPath)
                ?? .camera(entityId: card.cameraImage ?? card.entity)
            while !Task.isCancelled {
                if let loaded = await context.loadImage(source) {
                    image = loaded
                }
                try? await Task.sleep(for: Self.refreshInterval)
            }
        }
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
