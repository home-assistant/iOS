import HADashboardUIKit
import SwiftUI

/// What the row that adds something looks like.
struct DashboardConfigAddRow: View {
    let title: String

    var body: some View {
        HAListItemBase {
            HAListItemText(headline: title)
        } start: {
            HAListItemIcon(icon: .plusIcon)
        } end: {
            EmptyView()
        }
        .haThemedText()
        .background(Color.haCardBackground)
        .contentShape(Rectangle())
    }
}

#Preview {
    DashboardConfigAddRow(title: "Add card")
        .padding()
}
