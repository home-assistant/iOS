#if os(tvOS)
import SwiftUI

/// What a media player plays: its artwork, the title and who it is by. Selecting it opens the
/// player's controls.
struct TVMediaCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    @ObservedObject private var entity: DashboardEntityObservable
    @State private var picture: UIImage?

    private let card: HADashboardMediaControlCard
    private static let artworkSize: CGFloat = 212

    init(card: HADashboardMediaControlCard, entity: DashboardEntityObservable) {
        self.card = card
        self.entity = entity
    }

    var body: some View {
        let presenter = context.presenter
        let state = entity.entity
        let attributes = state?.attributes.dictionary ?? [:]
        let name = presenter.text(card.name, defaultParts: [], entityId: card.entity, entity: state)
            ?? presenter.name(entityId: card.entity, entity: state)
        let title = MediaPlayerPresentation.title(attributes["media_title"] as? String)
        let line = title == nil ? state.map(presenter.stateText) : MediaPlayerPresentation
            .description(attributes: attributes)
        Button {
            context.run(.moreInfo(entityId: card.entity))
        } label: {
            HStack(spacing: 28) {
                artwork(state.map { presenter.icon(entityId: card.entity, entity: $0) } ?? .castIcon)
                VStack(alignment: .leading, spacing: 8) {
                    TVCardText(text: name, isSecondary: true)
                        .font(.system(size: 25, weight: .medium))
                    TVCardText(text: title ?? line ?? "")
                        .font(.system(size: 33, weight: .semibold))
                    if title != nil, let line, !line.isEmpty {
                        TVCardText(text: line, isSecondary: true)
                            .font(.system(size: 27))
                    }
                }
                .lineLimit(1)
                Spacer(minLength: 0)
            }
            .padding(TVDashboardMetrics.cardPadding)
        }
        .buttonStyle(TVCardButtonStyle())
        .serverPicture((attributes["entity_picture"] as? String).map(DashboardImageSource.serverPath), into: $picture)
        .accessibilityElement(children: .combine)
    }

    private func artwork(_ icon: MaterialDesignIcons) -> some View {
        ZStack {
            if let picture {
                Image(uiImage: picture)
                    .resizable()
                    .scaledToFill()
            } else {
                theme.color(.primary).opacity(0.2)
                MaterialIcon(icon: icon, size: 80)
                    .foregroundStyle(theme.color(.primary))
            }
        }
        .frame(width: Self.artworkSize, height: Self.artworkSize)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

#Preview {
    if let card = HADashboardMediaControlCard(value: ["entity": "media_player.speaker"]) {
        TVMediaCardView(
            card: card,
            entity: TVDashboardPreviewFixtures.context.states.observable(for: "media_player.speaker")
        )
        .padding(80)
        .environmentObject(TVDashboardPreviewFixtures.context)
    }
}
#endif
