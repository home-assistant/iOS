import SwiftUI

/// A card as a dashboard draws it, for the dashboard's editor: always there, whatever its conditions
/// say, so that it can be found and edited (`hui-card` with `preview`).
///
/// It still answers to a tap; what edits it covers that.
public struct DashboardCardPreview: View {
    private let card: HADashboardCard

    /// A card that shows nothing, as an empty markdown one, is still there to be tapped.
    private static let minimumHeight: CGFloat = 40

    public init(card: HADashboardCard) {
        self.card = card
    }

    public var body: some View {
        DashboardCardView(card: Self.shown(card))
            .environment(\.haCardFillsHeight, Self.fillsHeight(card))
            .frame(maxWidth: .infinity, minHeight: Self.minimumHeight)
    }

    /// The card itself, or what a conditional one holds.
    static func shown(_ card: HADashboardCard) -> HADashboardCard {
        guard case let .conditional(conditional) = card.content else {
            return card
        }
        return shown(conditional.card)
    }

    private static func fillsHeight(_ card: HADashboardCard) -> Bool {
        if case .count = card.gridSize.rows {
            return true
        }
        return false
    }
}

#Preview {
    VStack {
        DashboardCardPreview(card: DashboardPreviewFixtures.card(yaml: "type: tile\nentity: light.ceiling"))
        DashboardCardPreview(card: DashboardPreviewFixtures.card(yaml: "type: custom:mine"))
    }
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
