import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// A floor, an area, a device or an entity of the home, further in than what it is part of.
struct DashboardCardPickerTreeRow: View {
    let row: DashboardCardPickerRow
    /// Nothing, for a row that holds no others.
    let isExpanded: Bool?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HAListItemBase {
                HAListItemText(headline: row.node.name)
            } start: {
                if let icon = row.node.icon {
                    HAListItemIcon(icon: MaterialDesignIcons(serversideValueNamed: icon, fallback: .shapeIcon))
                }
            } end: {
                if let isExpanded {
                    HAListItemIcon(icon: .chevronDownIcon)
                        .rotationEffect(.degrees(isExpanded ? 180 : 0))
                }
            }
            .padding(.leading, CGFloat(row.depth) * DesignSystem.Spaces.two)
            .haThemedText()
            .background(Color.haCardBackground)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(row.node.name)
        .accessibilityAddTraits(.isButton)
        .accessibilityAction(.default, action)
    }
}

#Preview {
    DashboardCardPickerTreeRow(
        row: DashboardCardPickerRow(
            node: DashboardEntityTree(context: DashboardPanelsPreviewFixtures.context).home[0],
            depth: 1
        ),
        isExpanded: true
    ) {}
}
