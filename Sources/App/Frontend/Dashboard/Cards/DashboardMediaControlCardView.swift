import Shared
import SwiftUI

/// A media player with its transport controls: the app's side of the frontend's
/// `hui-media-control-card`.
struct DashboardMediaControlCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    @State private var artwork: UIImage?

    private let card: HADashboardMediaControlCard

    init(card: HADashboardMediaControlCard, entity: DashboardEntityObservable) {
        self.card = card
        self.entity = entity
    }

    /// The bits of `MediaPlayerEntityFeature` the card's buttons depend on.
    private enum Feature {
        static let pause = 1
        static let previousTrack = 16
        static let nextTrack = 32
        static let play = 16384
    }

    var body: some View {
        let presenter = context.presenter
        let state = entity.entity
        let attributes = state?.attributes.dictionary ?? [:]
        let features = (attributes["supported_features"] as? NSNumber)?.intValue ?? 0
        let isPlaying = state?.state == "playing"
        let isOff = ["off", "unavailable", "unknown", nil].contains(state?.state)
        let picture = attributes["entity_picture"] as? String
        func call(_ service: String) {
            context.callService(domain: "media_player", service: service, entityId: card.entity)
        }
        return HAMediaControlCard(
            name: presenter.text(card.name, defaultParts: [], entityId: card.entity, entity: state)
                ?? presenter.name(entityId: card.entity, entity: state),
            icon: presenter.icon(entityId: card.entity, entity: state),
            title: (attributes["media_title"] as? String) ?? state.map(presenter.stateText),
            subtitle: attributes["media_artist"] as? String ?? attributes["media_series_title"] as? String,
            artwork: artwork.map(Image.init(uiImage:)),
            isPlaying: isPlaying,
            onPlayPause: isOff || features & (Feature.play | Feature.pause) == 0 ? nil : { call("media_play_pause") },
            onPrevious: isOff || features & Feature.previousTrack == 0 ? nil : { call("media_previous_track") },
            onNext: isOff || features & Feature.nextTrack == 0 ? nil : { call("media_next_track") },
            onMore: { context.run(.moreInfo(entityId: card.entity)) }
        )
        .task(id: picture) {
            guard let picture else {
                artwork = nil
                return
            }
            artwork = await context.loadImage(.serverPath(picture))
        }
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
