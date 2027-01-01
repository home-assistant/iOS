import HAKit
import SwiftUI

/// What an entity read and did, on a screen of its own: what the history button of an entity
/// with controls opens. The app's side of the frontend's `ha-more-info-history-and-logbook`.
struct DashboardMoreInfoHistoryScreen: View {
    @EnvironmentObject private var context: DashboardContext

    let entity: HAEntity

    var body: some View {
        ScrollView {
            TimelineView(.periodic(from: .now, by: 30)) { timeline in
                DashboardMoreInfoHistorySections(
                    entity: entity,
                    now: timeline.date,
                    isOwnScreen: true
                )
                .padding(DesignSystem.Spaces.three)
            }
        }
        .haThemedText()
        .haDialogSurface()
        .haThemedNavigationTitle()
        .navigationTitle(context.strings.history)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.context.states.entity("light.ceiling") {
        NavigationStack {
            DashboardMoreInfoHistoryScreen(entity: entity)
        }
        .environmentObject(DashboardPreviewFixtures.context)
    }
}
