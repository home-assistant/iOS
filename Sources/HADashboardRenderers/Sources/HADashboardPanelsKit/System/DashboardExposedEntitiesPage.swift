import HADashboardUIKit
import SwiftUI

/// The entities a voice assistant is given (`ha-config-voice-assistants-expose`), pushed from the
/// voice assistants page: searchable, each by its icon, name and id. Tapping one opens its details.
struct DashboardExposedEntitiesPage: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @EnvironmentObject private var context: DashboardContext
    let assistant: VoiceAssistant
    let entityIds: [String]
    @State private var search = ""

    private var strings: DashboardSystemStrings {
        panelStrings.system
    }

    var body: some View {
        let shown = entityIds
            .map { (entityId: $0, name: context.entityName($0)) }
            .filter { search.isEmpty || $0.name.localizedCaseInsensitiveContains(search)
                || $0.entityId.localizedCaseInsensitiveContains(search)
            }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        HAInsetList {
            Section {
                ForEach(shown, id: \.entityId) { entity in
                    Button {
                        context.run(.moreInfo(entityId: entity.entityId))
                    } label: {
                        Label {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(entity.name)
                                    .haTextStyle(.primary)
                                if let area = context.hass.context(of: entity.entityId).area?.name {
                                    Text(area)
                                        .haFont(.footnote)
                                        .haTextStyle(.secondary)
                                }
                            }
                        } icon: {
                            MaterialDesignIconsImage(
                                icon: context.presenter.icon(
                                    entityId: entity.entityId,
                                    entity: context.states.entity(entity.entityId)
                                ),
                                size: 24
                            )
                            .haTextStyle(.secondary)
                        }
                    }
                }
            } header: {
                Text(strings.voiceExposedEntities(entityIds.count))
            }
        }
        .searchable(text: $search, prompt: Text(strings.search))
        .navigationTitle(assistant.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        DashboardExposedEntitiesPage(assistant: .assist, entityIds: ["light.kitchen"])
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
