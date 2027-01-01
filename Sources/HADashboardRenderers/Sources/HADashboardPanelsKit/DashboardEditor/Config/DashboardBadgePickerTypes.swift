import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// Every type of badge, each drawn with an entity of this home (`hui-badge-picker`).
struct DashboardBadgePickerTypes: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject var model: DashboardCardPickerModel
    let onPick: (HADashboardValue) -> Void

    var body: some View {
        let words = context.strings.form.words
        DashboardCardPickerGrid {
            ForEach(model.badges.matching(model.cardSearch)) { entry in
                let stub = model.badgeStub(entry.type)
                DashboardCardPickerTile(
                    title: entry.name,
                    description: entry.description,
                    card: stub,
                    kind: .badge
                ) {
                    onPick(stub)
                }
            }
        }
        DashboardCardPickerTile(
            title: words.text("badge.generic.manual"),
            description: words.text("badge.generic.manual_description")
        ) {
            onPick(["type": ""])
        }
    }
}

#Preview {
    ScrollView {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
            DashboardBadgePickerTypes(model: DashboardCardPickerModel(
                context: DashboardPanelsPreviewFixtures.context,
                dashboard: .null,
                kind: .badge
            )) { _ in }
        }
        .padding()
    }
    .dashboardConfigPreview([:])
}
