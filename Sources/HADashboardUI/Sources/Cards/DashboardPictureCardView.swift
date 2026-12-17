import SwiftUI

/// The `picture` card: an image, which can act on a tap.
struct DashboardPictureCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    @State private var image: UIImage?

    private let card: HADashboardPictureCard

    /// - Parameter entity: The card's `image_entity`, whose picture is shown in place of `image`.
    init(card: HADashboardPictureCard, entity: DashboardEntityObservable) {
        self.card = card
        self.entity = entity
    }

    var body: some View {
        let path = entity.entity?.attributes.dictionary["entity_picture"] as? String ?? card.image
        let hasAction = card.tapAction != nil && card.tapAction != HADashboardAction.none
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.oneAndHalf))
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        context.run(card.tapAction)
                    }
                    .haHoldAction(context.hold(card.holdAction))
                    .accessibilityLabel(card.altText ?? "")
                    .accessibilityAddTraits(hasAction ? .isButton : [])
                    .accessibilityHidden(card.altText == nil && !hasAction)
            } else {
                // The picture's place, held while it is on its way.
                HACard {
                    MaterialDesignIconsImage(icon: .imageOutlineIcon, size: 32)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, minHeight: HADashboardGrid.sectionRowHeight * 2)
                }
                .accessibilityHidden(true)
            }
        }
        .task(id: path) {
            guard let path else {
                image = nil
                return
            }
            image = await context.loadImage(.serverPath(path))
        }
    }
}

#Preview {
    DashboardCardView(card: DashboardPreviewFixtures.card(yaml: "type: picture\nimage: /local/house.png"))
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
}
