import HAKit
import SwiftUI

/// The sun's details: its row, when it rises and sets next, and where it is in the sky. The
/// app's side of the frontend's `more-info-sun`.
struct DashboardMoreInfoSunView: View {
    @EnvironmentObject private var context: DashboardContext

    let entity: HAEntity
    let now: Date

    var body: some View {
        let presenter = context.presenter
        let moments = SunRules.moments(attributes: entity.attributes.dictionary).map { moment, date in
            HAMoreInfoSunRow(
                id: moment.rawValue,
                label: moment == .rising ? context.strings.sunRising : context.strings.sunSetting,
                date: date,
                value: presenter.timeText(date)
            )
        }
        // `state-card-content { margin-bottom: var(--ha-space-4) }`
        VStack(spacing: DesignSystem.Spaces.two) {
            DashboardMoreInfoStateView(entity: entity, now: now)
            HAMoreInfoSun(
                rows: moments + [
                    HAMoreInfoSunRow(
                        id: "elevation",
                        label: context.strings.sunElevation,
                        value: presenter.attributeText("elevation", of: entity)
                    ),
                    HAMoreInfoSunRow(
                        id: "azimuth",
                        label: context.strings.sunAzimuth,
                        value: presenter.attributeText("azimuth", of: entity)
                    ),
                ],
                now: now
            )
        }
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.entity("sun.sun", "below_horizon", [
        "next_rising": "2026-12-18T07:46:00+00:00", "next_setting": "2026-12-18T15:27:00+00:00",
        "elevation": -34.24, "azimuth": 275.57,
    ]) {
        DashboardMoreInfoSunView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
