#if os(tvOS)
import SwiftUI

/// The `picture` card: an image filling the card. Selecting it does what the card is set to.
struct TVPictureCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    @ObservedObject private var entity: DashboardEntityObservable
    @State private var picture: UIImage?

    private let card: HADashboardPictureCard

    /// - Parameter entity: The card's `image_entity`, whose picture is shown in place of `image`.
    init(card: HADashboardPictureCard, entity: DashboardEntityObservable) {
        self.card = card
        self.entity = entity
    }

    var body: some View {
        let path = entity.entity?.attributes.dictionary["entity_picture"] as? String ?? card.imageSource?.source
        Button {
            context.run(card.tapAction)
        } label: {
            TVFittedPicture(picture: picture)
        }
        .buttonStyle(TVCardButtonStyle(focus: .border))
        .serverPicture(path.map(DashboardImageSource.serverPath), into: $picture)
        .accessibilityLabel(card.altText ?? "")
    }
}

#Preview {
    TVPictureCardView(
        card: HADashboardPictureCard(value: ["image": "/local/house.png"]),
        entity: TVDashboardPreviewFixtures.context.states.observable(for: "")
    )
    .padding(80)
    .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
