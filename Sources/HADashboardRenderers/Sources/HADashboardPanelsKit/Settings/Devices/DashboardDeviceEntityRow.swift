import HADashboardUIKit
import SwiftUI

/// An entity on its device's page, as the frontend's entity rows are: its icon in the colour of
/// its state, its name, and a switch for one that can be switched or its state for any other. A
/// tap opens its details.
struct DashboardDeviceEntityRow: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject var entity: DashboardEntityObservable
    let name: String

    var body: some View {
        let entityId = entity.entityId
        let state = entity.entity
        let toggle = DashboardEntityRowToggle(entity: state)
        HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
            Button {
                context.perform(.moreInfo(entityId: entityId))
            } label: {
                DashboardConfigRow(title: name, isDimmed: state == nil) {
                    DashboardConfigIcon(
                        icon: context.presenter.icon(entityId: entityId, entity: state),
                        color: state.map { context.presenter.color(entity: $0) }
                    )
                } trailing: {
                    if let state, toggle == nil {
                        Text(context.presenter.stateText(state))
                            .haTextStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                .contentShape(Rectangle())
            }
            // Of its own, so that a tap on the switch is not one on the row.
            .buttonStyle(.plain)
            toggle
        }
        .haTextTint()
        .haThemedFont()
    }
}

#Preview {
    List {
        DashboardDeviceEntityRow(
            entity: DashboardConfigPreviewFixtures.context.states.observable(for: "light.ceiling"),
            name: "Ceiling light"
        )
        DashboardDeviceEntityRow(
            entity: DashboardConfigPreviewFixtures.context.states.observable(for: "sensor.living_room_temperature"),
            name: "Temperature"
        )
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
