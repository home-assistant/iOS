import Shared
import SwiftUI

/// The `trend-graph` feature: a line of what a sensor read over the last day.
struct DashboardTrendGraphFeatureView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    @State private var history: [Double] = []

    init(entity: DashboardEntityObservable) {
        self.entity = entity
    }

    /// How far back the frontend's feature looks.
    private static let hours = 24

    var body: some View {
        let current = entity.entity.flatMap { Double($0.state) }
        // The reading the sensor has now ends the line.
        HASparkline(
            values: history.isEmpty ? [] : history + [current].compactMap { $0 },
            // The colour of the tile's icon, as in the frontend, where the line is the feature's.
            color: context.presenter.color(entity: entity.entity).opacity(0.5),
            height: HADashboardGrid.sectionRowHeight - DesignSystem.Spaces.two
        )
        .accessibilityHidden(true)
        .task(id: entity.entityId) {
            history = await context.loadHistory(entity.entityId, Self.hours)
        }
    }
}

#Preview {
    DashboardTrendGraphFeatureView(
        entity: DashboardPreviewFixtures.context.states.observable(for: "sensor.living_room_temperature")
    )
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
