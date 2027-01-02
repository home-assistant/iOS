import HADashboardUIKit
import SwiftUI

/// An automation, a scene or a script as the settings' pages list them beside a device or an
/// area: its icon, name and state. It pushes the read-only page about it.
struct DashboardAutomationLink<Host: DashboardPanelsHost>: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject var host: Host
    let entityId: String

    var body: some View {
        let entity = context.states.entity(entityId)
        NavigationLink {
            DashboardAutomationDetailPage(host: host, entityId: entityId)
                .modifier(host.surroundings())
        } label: {
            DashboardConfigRow(title: context.entityName(entityId), isDimmed: entity == nil) {
                DashboardConfigIcon(icon: context.presenter.icon(entityId: entityId, entity: entity))
            } trailing: {
                // A scene's state is when it was last activated, which its own page says.
                if let entity, Domain(entityId: entityId) != .scene {
                    Text(context.presenter.stateText(entity))
                        .haTextStyle(.secondary)
                        .lineLimit(1)
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        List {
            DashboardAutomationLink(
                host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
                entityId: "automation.morning_lights"
            )
        }
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
