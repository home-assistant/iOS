import HADashboardUIKit
import HAKit
import SwiftUI

/// An entity's state in full, pushed from the developer tools' states: its id, state, when it last
/// changed and was updated, and its attributes as YAML, with a button to its details.
struct DashboardStateDetailView: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @EnvironmentObject private var context: DashboardContext
    let entityId: String

    private var strings: DashboardSystemStrings {
        panelStrings.system
    }

    var body: some View {
        let entity = context.states.entity(entityId)
        HAInsetList {
            Section {
                LabeledContent(strings.statesEntity, value: entityId)
                LabeledContent(strings.statesState, value: entity?.state ?? "—")
                if let entity {
                    LabeledContent(strings.statesLastChanged, value: format(entity.lastChanged))
                    LabeledContent(strings.statesLastUpdated, value: format(entity.lastUpdated))
                }
            }
            .textSelection(.enabled)
            if let entity, !entity.attributes.dictionary.isEmpty {
                Section(strings.statesAttributes) {
                    Text(HADashboardValue(any: entity.attributes.dictionary).displayText)
                        .haFont(.footnote.monospaced())
                        .textSelection(.enabled)
                }
            }
            Section {
                Button(strings.statesMoreInfo) {
                    context.run(.moreInfo(entityId: entityId))
                }
                Button(strings.statesCopyId) {
                    UIPasteboard.general.string = entityId
                }
            }
        }
        .navigationTitle(context.entityName(entityId))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func format(_ date: Date) -> String {
        context.presenter.dateTimeWithSecondsText(date)
    }
}

#Preview {
    NavigationStack {
        DashboardStateDetailView(entityId: "light.ceiling")
    }
    .environmentObject(DashboardPanelsPreviewFixtures.context)
}
