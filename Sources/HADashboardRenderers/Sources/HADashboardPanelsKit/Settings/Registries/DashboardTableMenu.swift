import HADashboardUIKit
import SwiftUI

/// The menu that sorts and groups a table, for the pages whose table on the web has both: the
/// columns to sort by, the chosen one with its direction, and those to group by.
public struct DashboardTableMenu<Column: Hashable & Sendable>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @Binding var arrangement: TableArrangement<Column>
    let sortable: [Column]
    let groupable: [Column]
    let title: (Column) -> String

    public init(
        arrangement: Binding<TableArrangement<Column>>,
        sortable: [Column],
        groupable: [Column],
        title: @escaping (Column) -> String
    ) {
        _arrangement = arrangement
        self.sortable = sortable
        self.groupable = groupable
        self.title = title
    }

    public var body: some View {
        Menu {
            Section(strings.config.sortBy(title(arrangement.sort))) {
                ForEach(sortable, id: \.self) { column in
                    Button {
                        arrangement.choose(column)
                    } label: {
                        if column == arrangement.sort {
                            Label(title(column), systemSymbol: arrangement.isAscending ? .chevronUp : .chevronDown)
                        } else {
                            Text(title(column))
                        }
                    }
                }
            }
            Section(arrangement.group.map { strings.config.groupBy(title($0)) } ?? strings.config.dontGroup) {
                ForEach(groupable, id: \.self) { column in
                    DashboardConfigMenuCheck(title: title(column), isOn: Binding(
                        get: { arrangement.group == column },
                        set: { arrangement.group = $0 ? column : nil }
                    ))
                }
            }
        } label: {
            Label(strings.config.sortBy(title(arrangement.sort)), systemSymbol: .arrowUpArrowDown)
        }
    }
}

#Preview {
    NavigationStack {
        Text(verbatim: "Table")
            .toolbar {
                DashboardTableMenu(
                    arrangement: .constant(TableArrangement(sort: "Name", group: "Type")),
                    sortable: ["Name", "Type", "Port"],
                    groupable: ["Type"],
                    title: { $0 }
                )
            }
    }
}
