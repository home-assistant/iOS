import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// An entity that was searched for, with where it is and what it is.
struct DashboardCardPickerEntityRow: View {
    @EnvironmentObject private var context: DashboardContext
    let entry: DashboardEntityTree.Entry
    let action: () -> Void

    private var place: String? {
        entry.place.isEmpty ? nil : entry.place.joined(separator: " ▸ ")
    }

    var body: some View {
        Button(action: action) {
            HAListItemBase {
                HAListItemText(headline: entry.name, supportingText: place)
            } start: {
                HAListItemIcon(icon: context.presenter.icon(
                    entityId: entry.id,
                    entity: context.states.entity(entry.id)
                ))
            } end: {
                Text(entry.domain)
                    .haFont(.footnote)
                    .haTextStyle(.secondary)
            }
            .haThemedText()
            .background(Color.haCardBackground)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    HAGroupedList {
        ForEach(DashboardEntityTree(context: DashboardPanelsPreviewFixtures.context).entries.prefix(3)) { entry in
            DashboardCardPickerEntityRow(entry: entry) {}
        }
    }
    .padding()
    .dashboardConfigPreview([:])
}
