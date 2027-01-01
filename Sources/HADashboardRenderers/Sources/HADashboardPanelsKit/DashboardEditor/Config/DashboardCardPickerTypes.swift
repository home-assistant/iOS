import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// Every type of card, each drawn with entities of this home (`hui-card-picker`).
struct DashboardCardPickerTypes: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject var model: DashboardCardPickerModel
    let onPick: (HADashboardValue) -> Void

    private var words: DashboardFrontendWords {
        context.strings.form.words
    }

    var body: some View {
        let catalog = model.catalog
        if model.cardSearch.isEmpty {
            if !catalog.suggested.isEmpty {
                section("card.generic.suggested_cards", catalog.suggested)
            }
            section("card.generic.core_cards", catalog.core)
            HAFormExpandable(title: words.text("card.generic.energy_cards")) {
                grid(catalog.energy)
            }
        } else {
            grid(catalog.matching(model.cardSearch))
        }
        DashboardCardPickerTile(
            title: words.text("card.generic.manual"),
            description: words.text("card.generic.manual_description")
        ) {
            onPick(["type": ""])
        }
    }

    @ViewBuilder
    private func section(_ title: String, _ entries: [DashboardCardCatalog.Entry]) -> some View {
        Text(words.text(title))
            .haFont(.subheadline)
            .haTextStyle(.secondary)
            .accessibilityAddTraits(.isHeader)
        grid(entries)
    }

    private func grid(_ entries: [DashboardCardCatalog.Entry]) -> some View {
        DashboardCardPickerGrid {
            ForEach(entries) { entry in
                DashboardCardPickerTile(
                    title: entry.name,
                    description: entry.description,
                    card: entry.showsPreview ? model.stub(entry.type) : nil
                ) {
                    onPick(model.stub(entry.type))
                }
            }
        }
    }
}

#Preview {
    ScrollView {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
            DashboardCardPickerTypes(model: DashboardCardPickerModel(
                context: DashboardPanelsPreviewFixtures.context,
                dashboard: .null
            )) { _ in }
        }
        .padding()
    }
    .dashboardConfigPreview([:])
}
