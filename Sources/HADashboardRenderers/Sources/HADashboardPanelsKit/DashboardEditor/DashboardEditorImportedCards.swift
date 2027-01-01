import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The cards a view of sections has from another layout, or that were moved to it: only shown while it
/// is edited, to be moved to a section ("Imported cards" of `hui-sections-view`).
struct DashboardEditorImportedCards: View {
    @EnvironmentObject private var model: DashboardEditorModel

    let viewIndex: Int

    var body: some View {
        let list = DashboardConfigPath.view(viewIndex).appending("cards")
        let cards = model.document.items(in: list)
        if !cards.isEmpty {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                    Text(model.strings.importedCards)
                        .haFont(.headline)
                        .accessibilityAddTraits(.isHeader)
                    Text(model.strings.importedCardsDescription)
                        .haFont(.subheadline)
                        .haTextStyle(.secondary)
                }
                HADashboardGrid(columns: HADashboardGrid.sectionColumns) {
                    ForEach(cards) { item in
                        let card = HADashboardParser.card(from: item.value)
                        DashboardEditorCard(item: item, card: card, place: .imported, count: cards.count)
                            .dashboardGridCell(for: card)
                    }
                }
            }
            .frame(maxWidth: HADashboardColumns.maximumColumnWidth, alignment: .leading)
        }
    }
}

#Preview {
    DashboardEditorImportedCards(viewIndex: 0)
        .padding()
        .dashboardEditorPreview()
}
