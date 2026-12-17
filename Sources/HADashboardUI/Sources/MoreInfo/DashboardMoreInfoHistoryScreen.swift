import HAKit
import SwiftUI

/// What an entity read and did, on a screen of its own: what the history button of an entity
/// with controls opens. The app's side of the frontend's `ha-more-info-history-and-logbook`.
struct DashboardMoreInfoHistoryScreen: View {
    @EnvironmentObject private var context: DashboardContext

    let entity: HAEntity
    /// Opens the frontend's own history and logbook for the entity.
    var onShowMore: (() -> Void)?

    var body: some View {
        ScrollView {
            TimelineView(.periodic(from: .now, by: 30)) { timeline in
                DashboardMoreInfoHistorySections(
                    entity: entity,
                    now: timeline.date,
                    onShowMore: onShowMore,
                    isOwnScreen: true
                )
                .padding(DesignSystem.Spaces.three)
            }
        }
        .background(Color.haCardBackground.ignoresSafeArea())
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
