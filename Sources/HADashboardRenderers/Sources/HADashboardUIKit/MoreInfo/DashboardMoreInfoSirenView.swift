import HAKit
import SwiftUI

/// The details of a siren: one large switch with a speaker on it, and, for a siren that can be
/// told a tone, a volume or how long to sound, "More controls" to set them and turn it on with
/// them. The app's side of the frontend's `more-info-siren` and the dialog it opens,
/// `ha-more-info-siren-advanced-controls`.
///
/// "More controls" has no chevron: what it opens is a sheet over the details, as the frontend's
/// is a dialog over its dialog.
struct DashboardMoreInfoSirenView: View {
    @EnvironmentObject private var context: DashboardContext
    @State private var isShowingControls = false

    let entity: HAEntity
    let now: Date

    var body: some View {
        let controls = SirenControls(entity: entity)
        DashboardMoreInfoToggleView(
            entity: entity,
            now: now,
            onMoreControls: controls.hasAdvancedControls ? { isShowingControls = true } : nil
        )
        .sheet(isPresented: $isShowingControls) {
            DashboardSirenControlsSheet(entityId: entity.entityId, controls: controls)
                .haSystemText()
                .environmentObject(context)
        }
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.context.states.entity("switch.coffee_machine") {
        DashboardMoreInfoSirenView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
