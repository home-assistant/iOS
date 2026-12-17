import SwiftUI

/// A media player with its transport controls: the app's side of the frontend's
/// `hui-media-control-card`.
struct DashboardMediaControlCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    @State private var artwork: UIImage?
    @State private var palette: ArtworkPalette?
    @State private var placeholder: UIImage?

    private let card: HADashboardMediaControlCard

    init(card: HADashboardMediaControlCard, entity: DashboardEntityObservable) {
        self.card = card
        self.entity = entity
    }

    /// What the frontend draws on the trailing half of a card with no artwork.
    private static let placeholderPath = "/static/images/card_media_player_bg.png"
    /// How often a card with nothing moving on it is looked at again.
    private static let idleInterval: TimeInterval = 3600

    var body: some View {
        let presenter = context.presenter
        let state = entity.entity
        let attributes = state?.attributes.dictionary ?? [:]
        let stateValue = state?.state ?? Domain.State.unavailable.rawValue
        let features = (attributes["supported_features"] as? NSNumber)?.intValue ?? 0
        let isActive = EntityStateActivity.isActive(entityId: card.entity, state: stateValue)
        let isUnreadable = Domain.State.unreadable.contains(state: stateValue)
        // Off, and nothing a tap could do about it, is as good as out of reach.
        let isOffState = !isActive && !isUnreadable
        let isUnavailable = stateValue == Domain.State.unavailable.rawValue
            || (isOffState && !MediaPlayerFeature.turnOn.isSupported(by: features))
        let buttons = isUnavailable ? [] : MediaPlayerPresentation.withoutSecondaryStop(
            MediaPlayerPresentation.buttons(entityId: card.entity, state: stateValue, attributes: attributes),
            attributes: attributes
        )
        let picture = attributes["entity_picture_local"] as? String ?? attributes["entity_picture"] as? String
        let showsProgress = MediaPlayerPresentation.showsProgress(state: stateValue, attributes: attributes)
        let duration = (attributes["media_duration"] as? NSNumber)?.doubleValue ?? 0
        let title = isUnavailable ? nil : MediaPlayerPresentation.title(attributes["media_title"] as? String)
        let description = isUnavailable ? "" : MediaPlayerPresentation.description(attributes: attributes)
        // The bar moves with the clock while something plays.
        let isMoving = showsProgress && stateValue == MediaPlayerState.playing.rawValue
        TimelineView(.periodic(from: .now, by: isMoving ? 1 : Self.idleInterval)) { timeline in
            HAMediaControlCard(
                name: presenter.text(card.name, defaultParts: [], entityId: card.entity, entity: state)
                    ?? presenter.name(entityId: card.entity, entity: state),
                icon: presenter.icon(entityId: card.entity, entity: state),
                title: title,
                subtitle: description.isEmpty ? nil : description,
                artwork: artwork.map(Image.init(uiImage:)),
                placeholder: placeholder.map(Image.init(uiImage:)),
                palette: artwork == nil ? nil : palette,
                isOff: isOffState || isUnavailable,
                controls: buttons.map { button in
                    HAMediaControl(
                        id: button.control.rawValue,
                        icon: button.icon,
                        label: button.control.label(context.strings),
                        isTransport: button.control.isTransport
                    ) {
                        context.callService(
                            domain: .mediaPlayer,
                            service: button.control.service,
                            entityId: card.entity,
                            data: MediaPlayerPresentation.data(for: button.control, attributes: attributes)
                        )
                    }
                },
                trailingControls: buttons.isEmpty ? [] : trailingControls(features: features, attributes: attributes),
                progress: showsProgress && duration > 0
                    ? MediaPlayerPresentation.position(
                        state: stateValue,
                        attributes: attributes,
                        updatedAt: state.flatMap { DashboardEntityAttributes($0).date("media_position_updated_at") },
                        now: timeline.date
                    ) / duration
                    : (showsProgress ? 0 : nil),
                onSeek: MediaPlayerFeature.seek.isSupported(by: features) ? { fraction in
                    context.callService(
                        domain: .mediaPlayer,
                        service: .mediaSeek,
                        entityId: card.entity,
                        data: ["seek_position": .number(fraction * duration)]
                    )
                } : nil,
                onMore: { context.run(.moreInfo(entityId: card.entity)) }
            )
        }
        .task(id: picture) {
            guard let picture else {
                artwork = nil
                palette = nil
                if placeholder == nil {
                    placeholder = await context.loadImage(.serverPath(Self.placeholderPath))
                }
                return
            }
            let image = await context.loadImage(.serverPath(picture))
            artwork = image
            // Reading the picture's colours is a pass over its pixels, kept off the main thread.
            palette = await Task.detached(priority: .userInitiated) {
                image?.cgImage.flatMap { ArtworkPalette(image: $0) }
            }.value
        }
    }

    /// Browsing and grouping are the details' to do: the buttons open them.
    private func trailingControls(features: Int, attributes: [String: Any]) -> [HAMediaControl] {
        var controls: [HAMediaControl] = []
        if MediaPlayerFeature.browseMedia.isSupported(by: features) {
            controls.append(HAMediaControl(
                id: "browse",
                icon: .playBoxMultipleIcon,
                label: context.strings.mediaBrowse
            ) {
                context.run(.moreInfo(entityId: card.entity))
            })
        }
        if MediaPlayerFeature.grouping.isSupported(by: features) {
            let members = (attributes["group_members"] as? [Any])?.count ?? 0
            controls.append(HAMediaControl(
                id: "join",
                icon: .speakerMultipleIcon,
                label: context.strings.mediaJoin,
                badge: members > 1 ? String(members) : nil
            ) {
                context.run(.moreInfo(entityId: card.entity))
            })
        }
        return controls
    }
}

#Preview {
    if let card = HADashboardMediaControlCard(value: ["entity": "media_player.speaker"]) {
        DashboardMediaControlCardView(
            card: card,
            entity: DashboardPreviewFixtures.context.states.observable(for: "media_player.speaker")
        )
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
    }
}
