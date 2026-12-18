import SwiftUI

/// Every case of an enum, searchable by either name.
struct RawValueListView: View {
    let title: String
    let rows: [RawValueRow]
    @State private var search = ""

    var body: some View {
        List(rows.filter {
            search.isEmpty || $0.rawValue.localizedCaseInsensitiveContains(search)
                || $0.name.localizedCaseInsensitiveContains(search)
        }) { row in
            LabeledContent(row.name) {
                Text(row.rawValue)
                    .font(.callout.monospaced())
            }
        }
        .searchable(text: $search)
        .navigationTitle(title)
    }
}

#Preview {
    NavigationStack {
        RawValueListView(
            title: "States",
            rows: [RawValueRow(name: "on", rawValue: "on"), RawValueRow(name: "off", rawValue: "off")]
        )
    }
}
