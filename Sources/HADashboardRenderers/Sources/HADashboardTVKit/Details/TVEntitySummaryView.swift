#if os(tvOS)
import SwiftUI

/// What an entity is and what it is doing, large: its picture or icon, its name, its state and since when.
struct TVEntitySummaryView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    @ObservedObject var entity: DashboardEntityObservable
    /// How far along the entity's main value is, as a ring around its icon.
    var fraction: Double?
    @State private var picture: UIImage?

    private static let cameraInterval: Duration = .seconds(2)

    var body: some View {
        let presenter = context.presenter
        let state = entity.entity
        let color = theme.color(presenter.themedColor(entity: state))
        VStack(spacing: 28) {
            if let picture {
                Image(uiImage: picture)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 560)
                    .clipShape(RoundedRectangle(cornerRadius: TVDashboardMetrics.cornerRadius, style: .continuous))
            } else {
                MaterialIcon(icon: presenter.icon(entityId: entity.entityId, entity: state), size: 160)
                    .foregroundStyle(color)
                    .frame(width: 290, height: 290)
                    .background(color.opacity(0.2), in: Circle())
                    .overlay {
                        if let fraction {
                            Circle()
                                .inset(by: -22)
                                .stroke(color.opacity(0.18), lineWidth: 12)
                            Circle()
                                .inset(by: -22)
                                .trim(from: 0, to: fraction)
                                .stroke(color, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                                .rotationEffect(.degrees(-90))
                        }
                    }
                    .padding(28)
                    .animation(.easeOut(duration: 0.25), value: fraction)
            }
            VStack(spacing: 10) {
                TVCardText(text: presenter.name(entityId: entity.entityId, entity: state))
                    .font(.system(size: 54, weight: .bold))
                    .multilineTextAlignment(.center)
                TVCardText(
                    text: presenter.text(
                        nil,
                        defaultParts: DashboardEntityPresenter.defaultStateParts(
                            forDomain: DashboardEntityState.domain(of: entity.entityId)
                        ),
                        entityId: entity.entityId,
                        entity: state
                    ) ?? "",
                    isSecondary: true
                )
                .font(.system(size: 36))
                if let state, playing == nil {
                    TimelineView(.everyMinute) { timeline in
                        TVCardText(text: sinceText(state.lastChanged, now: timeline.date), isSecondary: true)
                            .font(.system(size: 27))
                            .opacity(0.7)
                    }
                }
                if let playing {
                    TVCardText(text: playing)
                        .font(.system(size: 31))
                        .multilineTextAlignment(.center)
                }
            }
        }
        .serverPicture(source, refreshedEvery: isCamera ? Self.cameraInterval : nil, into: $picture)
    }

    /// How long ago the state changed, in the user's words.
    private func sinceText(_ date: Date, now: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = context.presenter.language
        return formatter.localizedString(for: min(date, now), relativeTo: now)
    }

    private var isCamera: Bool {
        DashboardEntityState.domain(of: entity.entityId) == Domain.camera.rawValue
    }

    private var source: DashboardImageSource? {
        if isCamera {
            return .camera(entityId: entity.entityId)
        }
        return (entity.entity?.attributes.dictionary["entity_picture"] as? String).map(DashboardImageSource.serverPath)
    }

    /// What a media player plays, and who it is by.
    private var playing: String? {
        guard let attributes = entity.entity?.attributes.dictionary,
              let title = MediaPlayerPresentation.title(attributes["media_title"] as? String) else {
            return nil
        }
        let line = MediaPlayerPresentation.description(attributes: attributes)
        return line.isEmpty ? title : "\(title)\n\(line)"
    }
}

#Preview {
    TVEntitySummaryView(entity: TVDashboardPreviewFixtures.context.states.observable(for: "media_player.speaker"))
        .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
