import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The card, badge or section being edited, as the dashboard will draw it; a card of a section at its
/// size in the section's grid. A configuration that says no type yet shows nothing, and neither does a
/// view, which is the page behind the dialog.
struct DashboardConfigPreview: View {
    @EnvironmentObject private var editing: DashboardConfigEditing

    let value: HADashboardValue
    let kind: DashboardConfigFormKind
    var grid: DashboardConfigGridPlace?

    var body: some View {
        if kind == .section {
            DashboardConfigSectionPreview(section: value, viewColumns: editing.viewColumns)
        } else if showsItem {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                Text(editing.strings.preview)
                    .haFont(.subheadline)
                    .haTextStyle(.secondary)
                drawn
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .allowsHitTesting(false)
        }
    }

    private var showsItem: Bool {
        switch kind {
        case .view, .viewHeader, .viewFooter: false
        case .badge: value != .object([:])
        default: value["type"]?.stringValue?.isEmpty == false
        }
    }

    @ViewBuilder
    private var drawn: some View {
        if kind == .badge {
            DashboardBadgePreview(badge: HADashboardParser.badge(from: value))
        } else {
            let card = HADashboardParser.card(from: value)
            if let grid {
                HADashboardGrid(columns: HADashboardGrid.sectionColumns * grid.sectionSpan) {
                    DashboardCardPreview(card: card)
                        .dashboardGridCell(for: card)
                }
            } else {
                DashboardCardPreview(card: card)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

#Preview {
    DashboardConfigPreview(
        value: DashboardConfigPreviewCards.tile,
        kind: .card,
        grid: DashboardConfigGridPlace(sectionSpan: 1)
    )
    .padding()
    .dashboardConfigPreview(DashboardConfigPreviewCards.tile)
}
