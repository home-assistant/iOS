import HADashboardUIKit
import HAKit
import SwiftUI

/// What the picked player is playing, at the foot of the media browser: its picture, title and
/// artist, and a button to play or pause. A tap opens the player's details. The frontend's
/// `ha-bar-media-player`, as far as a phone's bar goes.
struct DashboardMediaNowPlayingBar: View {
    @Environment(\.haRadii) private var radii
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardPanelStrings) private var strings
    @ObservedObject var entity: DashboardEntityObservable

    var body: some View {
        if let state = entity.entity {
            let attributes = DashboardEntityAttributes(state)
            let name = context.presenter.name(entityId: state.entityId, entity: state)
            let title = attributes.string("media_title")
            let playPause = MediaPlayerPlayback.buttons(of: state, controls: ["media_play_pause"]).first
            HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                DashboardMediaThumbnail(
                    path: attributes.string("entity_picture"),
                    icon: context.presenter.icon(entityId: state.entityId, entity: state)
                )
                .frame(width: 44, height: 44)
                .clipShape(RoundedRectangle(cornerRadius: radii(DesignSystem.CornerRadius.one)))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title ?? name)
                        .haFont(.subheadline.weight(.semibold))
                    Text(
                        title == nil
                            ? strings.mediaBrowserNothingPlaying
                            : attributes.string("media_artist") ?? name
                    )
                    .haFont(.footnote)
                    .haTextStyle(.secondary)
                }
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
                if let playPause {
                    Button {
                        context.callService(
                            domain: .mediaPlayer,
                            service: playPause.service,
                            entityId: state.entityId,
                            data: playPause.data
                        )
                    } label: {
                        MaterialDesignIconsImage(icon: playPause.icon, size: 28)
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain)
                    .disabled(playPause.isDisabled)
                    .accessibilityLabel(
                        state.state == "playing" ? context.strings.mediaPause : context.strings.mediaPlay
                    )
                }
            }
            .padding(DesignSystem.Spaces.one)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: radii(DesignSystem.CornerRadius.two)))
            .contentShape(Rectangle())
            .onTapGesture {
                context.perform(.moreInfo(entityId: state.entityId))
            }
        }
    }
}

#Preview {
    DashboardMediaNowPlayingBar(
        entity: DashboardPreviewFixtures.context.states
            .observable(for: "media_player.living_room")
    )
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
