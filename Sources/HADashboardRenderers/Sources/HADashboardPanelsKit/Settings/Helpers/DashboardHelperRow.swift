import HADashboardUIKit
import SwiftUI

/// A row of the helpers list, as a phone shows the frontend's table: the helper's icon and name,
/// its entity's id, its type, and what is wrong with it when it has no state.
struct DashboardHelperRow: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    let row: HelpersTableRow

    var body: some View {
        DashboardConfigRow(
            title: row.name,
            lines: [row.entityId, type].compactMap { $0 },
            isDimmed: row.status == .disabled
        ) {
            icon
        } trailing: {
            if let status {
                Text(status)
                    .haFont(.subheadline)
                    .haTextStyle(.secondary)
            } else if !row.isEditable {
                Image(systemSymbol: .pencilSlash)
                    .haTextStyle(.tertiary)
            }
        }
    }

    @ViewBuilder
    private var icon: some View {
        switch row.status {
        case .active:
            let entityId = row.entityId ?? ""
            DashboardConfigIcon(icon: context.presenter.icon(
                entityId: entityId,
                entity: context.states.entity(entityId)
            ))
        case .disabled:
            DashboardConfigIcon(icon: .cancelIcon, color: .haErrorColor)
        case .withoutEntity(.setupInProgress):
            DashboardConfigIcon(icon: .progressHelperIcon, color: .haErrorColor)
        case .withoutEntity:
            DashboardConfigIcon(icon: .alertCircleIcon, color: .haErrorColor)
        }
    }

    private var status: String? {
        switch row.status {
        case .active: nil
        case .disabled: strings.config.statusDisabled
        case .withoutEntity(.loaded): strings.config.statusUnavailable
        case let .withoutEntity(state): strings.config.entryState(state)
        }
    }

    private var type: String {
        HelperDomain(rawValue: row.type).map(strings.config.helperType) ?? context.presenter.integrationName(row.type)
    }
}

#Preview {
    List {
        DashboardHelperRow(row: HelpersTableRow(
            entityId: "input_boolean.guest_mode",
            name: "Guest mode",
            type: "input_boolean"
        ))
        DashboardHelperRow(row: HelpersTableRow(
            entityId: "counter.coffees",
            name: "Coffees today",
            type: "counter",
            isEditable: false
        ))
        DashboardHelperRow(row: HelpersTableRow(
            entityId: "sensor.old",
            name: "Old",
            type: "template",
            isDisabled: true
        ))
        DashboardHelperRow(row: HelpersTableRow(
            entry: ConfigEntry(entryId: "1", domain: "utility_meter", title: "Energy meter", state: .setupError)
        ))
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
