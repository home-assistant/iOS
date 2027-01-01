import HADashboardUIKit
import HAKit
import SwiftUI

/// The developer tools' states (`tools-state`), drawn the way the app's settings are: every
/// entity's state, by id, filtered by what is typed (in the id, the name, the state or the
/// attributes). An entity pushes its state and attributes in full.
public struct DashboardStatesToolPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @ObservedObject private var host: Host
    @ObservedObject private var states: DashboardStateStore
    @State private var filter = ""

    public init(host: Host) {
        self.host = host
        self.states = host.context.states
    }

    private var strings: DashboardSystemStrings {
        panelStrings.system
    }

    public var body: some View {
        let entities = states.all
            .filter { matches($0) }
            .sorted { $0.entityId < $1.entityId }
        HAInsetList {
            Section {
                if entities.isEmpty {
                    Text(strings.statesNoEntities)
                        .haTextStyle(.secondary)
                }
                ForEach(entities, id: \.entityId) { entity in
                    NavigationLink {
                        DashboardStateDetailView(entityId: entity.entityId)
                            .modifier(host.surroundings())
                    } label: {
                        row(entity)
                    }
                }
            }
        }
        .searchable(text: $filter, prompt: Text(strings.statesFilter))
        .navigationTitle(strings.toolsStates)
        .navigationBarTitleDisplayMode(.large)
    }

    private func row(_ entity: HAEntity) -> some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(entity.entityId)
                    .haFont(.subheadline.monospaced())
                Text(host.context.entityName(entity.entityId))
                    .haFont(.footnote)
                    .haTextStyle(.secondary)
            }
            Spacer(minLength: 8)
            Text(entity.state)
                .haFont(.subheadline)
                .haTextStyle(.secondary)
                .lineLimit(1)
        }
    }

    /// `tools-state`'s filters, in one field: the id or name, the state, or an attribute's name or
    /// value.
    private func matches(_ entity: HAEntity) -> Bool {
        let query = filter.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else {
            return true
        }
        if entity.entityId.localizedCaseInsensitiveContains(query)
            || entity.state.localizedCaseInsensitiveContains(query)
            || host.context.entityName(entity.entityId).localizedCaseInsensitiveContains(query) {
            return true
        }
        return entity.attributes.dictionary.contains { key, value in
            key.localizedCaseInsensitiveContains(query) || "\(value)".localizedCaseInsensitiveContains(query)
        }
    }
}

#Preview {
    NavigationStack {
        DashboardStatesToolPage(host: DashboardPanelsPreviewHost())
    }
}
