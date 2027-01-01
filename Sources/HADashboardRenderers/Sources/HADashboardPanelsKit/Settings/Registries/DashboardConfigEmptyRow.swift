import SwiftUI

/// What a section of the registries' pages says when it has nothing to list.
struct DashboardConfigEmptyRow: View {
    let text: String

    var body: some View {
        Text(text)
            .haTextStyle(.secondary)
            .haThemedFont()
    }
}

#Preview {
    List {
        DashboardConfigEmptyRow(text: "No devices")
    }
}
