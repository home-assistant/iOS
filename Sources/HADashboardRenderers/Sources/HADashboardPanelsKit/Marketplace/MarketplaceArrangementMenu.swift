import HADashboardUIKit
import SwiftUI

/// The menu that sorts and groups the list. Picking the column it is sorted by turns the order
/// around, and then lets go of it, as a heading of the frontend's table does.
struct MarketplaceArrangementMenu: View {
    @Environment(\.dashboardMarketplaceStrings) private var strings
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Binding var arrangement: MarketplaceListArrangement

    var body: some View {
        Menu {
            Section(title) {
                ForEach(MarketplaceSortColumn.allCases, id: \.self) { column in
                    Button {
                        arrangement.choose(column)
                    } label: {
                        if let sort = arrangement.sort, sort.column == column {
                            Label(strings.name(of: column), systemSymbol: sort.isDescending ? .chevronDown : .chevronUp)
                        } else {
                            Text(strings.name(of: column))
                        }
                    }
                }
            }
            Section(
                arrangement.grouping.map { panelStrings.config.groupBy(strings.name(of: $0)) }
                    ?? panelStrings.config.dontGroup
            ) {
                ForEach(MarketplaceGrouping.allCases, id: \.self) { grouping in
                    DashboardConfigMenuCheck(title: strings.name(of: grouping), isOn: Binding(
                        get: { arrangement.grouping == grouping },
                        set: { arrangement.grouping = $0 ? grouping : nil }
                    ))
                }
            }
        } label: {
            Label(title, systemSymbol: .arrowUpArrowDown)
        }
    }

    private var title: String {
        panelStrings.config.sortBy(arrangement.sort.map { strings.name(of: $0.column) } ?? "").trimmingCharacters(
            in: .whitespaces
        )
    }
}

#Preview {
    NavigationStack {
        Text(verbatim: "List")
            .toolbar {
                MarketplaceArrangementMenu(arrangement: .constant(MarketplaceListArrangement()))
            }
    }
}
