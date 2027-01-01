import SwiftUI

/// A card around a dial: the name in a bar with the button to the details, the dial as large as the
/// card lets it be, and the card's features under it. The thermostat and humidifier cards.
struct DashboardDialCard<Dial: View>: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.haCardFillsHeight) private var fillsHeight

    let title: String
    let entity: DashboardEntityObservable
    let entityId: String
    let features: [HADashboardCardFeature]
    /// The dial, at the diameter there is room for.
    @ViewBuilder let dial: (_ diameter: CGFloat) -> Dial

    var body: some View {
        HACard {
            VStack(spacing: 0) {
                HACardTitleBar(
                    title: title,
                    moreLabel: HADesignSystemEnvironment.current.strings.moreInformation
                ) {
                    context.run(.moreInfo(entityId: entityId))
                }
                if fillsHeight {
                    room
                } else {
                    DashboardDialSquare { room }
                }
                if !features.isEmpty {
                    DashboardCardFeaturesView(features: features, entity: entity)
                        .padding([.horizontal, .bottom], DesignSystem.Spaces.oneAndHalf)
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    private var room: some View {
        GeometryReader { proxy in
            dial(DashboardDialSquare.diameter(in: proxy.size))
                .frame(width: proxy.size.width, height: proxy.size.height)
        }
    }
}

#Preview {
    DashboardDialCard(
        title: "Living room",
        entity: DashboardPreviewFixtures.context.states.observable(for: "climate.living_room"),
        entityId: "climate.living_room",
        features: []
    ) { diameter in
        Circle()
            .stroke(Color.haPrimary, lineWidth: DesignSystem.Spaces.three)
            .frame(width: diameter, height: diameter)
    }
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
