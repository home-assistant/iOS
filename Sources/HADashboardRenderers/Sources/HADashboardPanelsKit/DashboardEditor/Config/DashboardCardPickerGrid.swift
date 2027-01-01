import HADashboardUIKit
import SwiftUI

/// The cards to pick from, as many next to each other as there is room for.
struct DashboardCardPickerGrid<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: 240), spacing: DesignSystem.Spaces.two, alignment: .top)],
            spacing: DesignSystem.Spaces.two,
            content: content
        )
    }
}

#Preview {
    DashboardCardPickerGrid {
        DashboardCardPickerTile(title: "Manual", description: "Write the YAML") {}
        DashboardCardPickerTile(title: "Clock", description: "Shows the time") {}
    }
    .padding()
}
