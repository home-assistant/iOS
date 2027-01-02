#if os(tvOS)
import SwiftUI

/// The `picture-glance` card: a picture with its title and a few entities at its foot. The picture
/// is one stop for the remote, and each entity another.
struct TVPictureGlanceCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dashboardTheme) private var theme
    @ObservedObject private var entity: DashboardEntityObservable
    @ObservedObject private var imageEntity: DashboardEntityObservable
    @FocusState private var isPictureFocused: Bool
    @State private var picture: UIImage?

    private let card: HADashboardPictureGlanceCard
    private static let defaultAspectRatio: CGFloat = 16 / 9
    private static let barHeight: CGFloat = 112
    /// How often a camera's frame is read again: the frontend's, for one that is not streaming.
    private static let cameraInterval: Duration = .seconds(10)

    init(
        card: HADashboardPictureGlanceCard,
        entity: DashboardEntityObservable,
        imageEntity: DashboardEntityObservable
    ) {
        self.card = card
        self.entity = entity
        self.imageEntity = imageEntity
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: TVDashboardMetrics.cornerRadius, style: .continuous)
        TVFittedPicture(
            picture: picture,
            aspectRatio: WebFrameAspectRatio.heightOverWidth(card.aspectRatio).map { 1 / $0 }
                ?? Self.defaultAspectRatio
        )
        .clipShape(shape)
        .overlay {
            // One above the other rather than one on the other: the remote finds its way down from the
            // picture to a button only when the button is not inside what has focus.
            VStack(spacing: 0) {
                pictureButton
                if card.title != nil || !card.entities.isEmpty {
                    bar
                }
            }
        }
        .overlay {
            shape
                .strokeBorder(
                    theme.focusFill.opacity(isPictureFocused ? 1 : 0),
                    lineWidth: TVDashboardMetrics.borderWidth
                )
                .allowsHitTesting(false)
        }
        .scaleEffect(isPictureFocused && !reduceMotion ? TVDashboardMetrics.borderedScale : 1)
        // One shadow for all of it, not one inside it for each thing on it.
        .compositingGroup()
        .focusShadow(isPictureFocused)
        .animation(reduceMotion ? nil : .easeOut(duration: 0.18), value: isPictureFocused)
        .serverPicture(
            source,
            refreshedEvery: card.cameraImage == nil ? nil : Self.cameraInterval,
            into: $picture
        )
    }

    private var pictureButton: some View {
        Button {
            context.run(
                card.tapAction,
                entityId: subject,
                fallback: subject == nil ? .none : .moreInfo(entityId: nil)
            )
        } label: {
            Color.clear
                .contentShape(Rectangle())
        }
        .buttonStyle(TVPlainButtonStyle())
        .focused($isPictureFocused)
        .accessibilityLabel(card.title ?? subject.map(context.entityName) ?? "")
    }

    private var bar: some View {
        HStack(spacing: 24) {
            if let title = card.title {
                Text(title)
                    .font(.system(size: 29, weight: .medium))
                    .foregroundStyle(.white)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
            ForEach(card.entities, id: \.entity) { row in
                TVPictureGlanceButton(
                    row: row,
                    size: card.entities.count > 5 ? 52 : TVDashboardMetrics.iconCircle,
                    entity: context.states.observable(for: row.entity)
                )
            }
        }
        .padding(.horizontal, 28)
        .frame(height: Self.barHeight)
        .background(
            .black.opacity(0.6),
            in: UnevenRoundedRectangle(
                bottomLeadingRadius: TVDashboardMetrics.cornerRadius,
                bottomTrailingRadius: TVDashboardMetrics.cornerRadius,
                style: .continuous
            )
        )
        .focusSection()
    }

    /// The entity the picture is about, whose details selecting it opens: a camera then plays.
    private var subject: String? {
        card.entity ?? card.cameraImage ?? card.imageEntity
    }

    private var source: DashboardImageSource? {
        PictureGlanceImage.source(of: card, entity: entity.entity, imageEntity: imageEntity.entity)
    }
}

#Preview {
    TVPictureGlanceCardView(
        card: HADashboardPictureGlanceCard(value: [
            "camera_image": "camera.front_door",
            "title": "Front door",
            "entities": ["light.ceiling", "lock.front_door"],
        ]),
        entity: TVDashboardPreviewFixtures.context.states.observable(for: ""),
        imageEntity: TVDashboardPreviewFixtures.context.states.observable(for: "")
    )
    .padding(80)
    .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
