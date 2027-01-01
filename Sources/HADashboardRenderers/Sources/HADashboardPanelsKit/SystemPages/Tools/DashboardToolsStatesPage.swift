import HADashboardUIKit
import HAKit
import SwiftUI

/// The developer tools' states (`tools-state`), drawn the way the app's settings are: every
/// entity's state, by id, narrowed by the search (every word found in what is known of the
/// entity, `*` for anything) and by the attribute filter (`name`, `value` or `name:value`). An
/// entity pushes its details, from which its state is set; Set state on the page has the entity
/// picked.
///
/// A link's query says what it opens on (``ToolsStateLink``): the search, the attribute filter,
/// and the entity that is open, on its details or on Set state.
public struct DashboardToolsStatesPage<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @ObservedObject private var host: Host
    @ObservedObject private var states: DashboardStateStore
    @State private var search: String
    @State private var attribute: String
    /// The entity a link opened, pushed once.
    @State private var linked: String?
    @State private var isSettingState = false
    private let link: ToolsStateLink

    public init(host: Host, link: ToolsStateLink = ToolsStateLink()) {
        self.host = host
        self.states = host.context.states
        self.link = link
        self._search = State(initialValue: link.search)
        self._attribute = State(initialValue: link.attribute)
        self._linked = State(initialValue: link.open)
    }

    private var strings: SystemPagesToolsStrings {
        pagesStrings.tools
    }

    public var body: some View {
        let entities = matching
        HAInsetList {
            Section {
                Button(strings.statesSetState) {
                    isSettingState = true
                }
            }
            Section {
                TextField(strings.statesAttribute, text: $attribute)
            } footer: {
                Text(strings.statesAttributeFilterHint)
            }
            Section {
                if entities.isEmpty {
                    Text(strings.statesNoMatches)
                        .haTextStyle(.secondary)
                }
                ForEach(entities, id: \.entityId) { entity in
                    NavigationLink {
                        DashboardToolsStatePage(host: host, entityId: entity.entityId)
                            .modifier(host.surroundings())
                    } label: {
                        row(entity)
                    }
                }
            }
        }
        .searchable(text: $search, prompt: Text(strings.statesSearch))
        .autocorrectionDisabled()
        .textInputAutocapitalization(.never)
        .navigationTitle(strings.statesTitle)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $isSettingState) {
            NavigationStack {
                DashboardToolsSetStateView(host: host, entityId: nil)
            }
            .modifier(host.surroundings())
        }
        .navigationDestination(isPresented: Binding(get: { linked != nil }, set: { isShown in
            if !isShown {
                linked = nil
            }
        })) {
            if let linked {
                DashboardToolsStatePage(host: host, entityId: linked, setsState: link.view == .setState)
                    .modifier(host.surroundings())
            }
        }
    }

    /// The entities the search and the attribute filter leave, by id.
    private var matching: [HAEntity] {
        let search = ToolsStateSearch(search)
        let attributeText = attribute.trimmingCharacters(in: .whitespaces)
        let attributeFilter = attributeText.isEmpty ? nil : ToolsStateAttributeFilter(attributeText)
        return states.all
            .filter { entity in
                let attributes = HADashboardValue(any: entity.attributes.dictionary).objectValue ?? [:]
                if let attributeFilter, !attributeFilter.matches(attributes: attributes) {
                    return false
                }
                return search.isEmpty || search.matches(parts: parts(of: entity, attributes: attributes))
            }
            .sorted { $0.entityId < $1.entityId }
    }

    /// What the search reads of an entity (`entitySearchText`): its id and names, what it is, its
    /// state, and its attributes' names and values.
    private func parts(of entity: HAEntity, attributes: [String: HADashboardValue]) -> [String] {
        var parts = [
            entity.entityId,
            attributes["friendly_name"]?.stringValue ?? "",
            host.context.entityName(entity.entityId),
            entity.domain,
            attributes["device_class"]?.stringValue ?? "",
            entity.state,
        ]
        for (name, value) in attributes {
            parts.append(name)
            parts.append(
                value.objectValue != nil || value.arrayValue != nil
                    ? ToolsJSON.string(value)
                    : value.displayText
            )
        }
        return parts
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
}

#Preview {
    NavigationStack {
        DashboardToolsStatesPage(host: DashboardSystemPagesPreviewHost())
    }
}
