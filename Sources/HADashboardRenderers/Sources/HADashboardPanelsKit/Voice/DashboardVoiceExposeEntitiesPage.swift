import HADashboardUIKit
import SwiftUI

/// Chooses entities to expose (`dialog-expose-entity`), in a sheet under the system's bar: the
/// entities not yet exposed to every assistant the page is about, searchable, each ticked when
/// chosen, and the button that exposes the ones chosen.
struct DashboardVoiceExposeEntitiesPage<Host: DashboardVoiceHost>: View {
    @Environment(\.dashboardVoiceStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    @State private var search = ""
    @State private var selected: Set<String> = []
    private let exposure: VoiceExposure
    private let onExpose: ([String]) -> Void

    init(host: Host, exposure: VoiceExposure, onExpose: @escaping ([String]) -> Void) {
        self.host = host
        self.exposure = exposure
        self.onExpose = onExpose
    }

    var body: some View {
        let offered = candidates
        ScrollView {
            LazyVStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                Text(strings.exposeTo(exposure.actionAssistants.map(strings.assistantName).joined(separator: ", ")))
                    .haFont(.system(size: 14))
                    .foregroundStyle(.secondary)
                if offered.isEmpty {
                    HAEmptyStateView(icon: .devicesIcon, description: strings.noEntities)
                } else {
                    HAGroupedList {
                        ForEach(offered, id: \.entityId) { candidate in
                            HAListItemButton {
                                toggle(candidate.entityId)
                            } content: {
                                HAListItemText(headline: candidate.name, supportingText: candidate.entityId)
                            } start: {
                                MaterialDesignIconsImage(
                                    icon: host.context.presenter.icon(
                                        entityId: candidate.entityId,
                                        entity: host.context.states.entity(candidate.entityId)
                                    ),
                                    size: 24
                                )
                            } end: {
                                MaterialDesignIconsImage(
                                    icon: selected.contains(candidate.entityId)
                                        ? .checkboxMarkedIcon
                                        : .checkboxBlankOutlineIcon,
                                    size: 24
                                )
                                .haTextStyle(
                                    .secondary,
                                    unless: selected.contains(candidate.entityId) ? Color.haPrimary : nil
                                )
                            }
                        }
                    }
                }
            }
            .padding(DesignSystem.Spaces.two)
        }
        .searchable(text: $search, prompt: Text(strings.search))
        .navigationTitle(strings.exposeEntities)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(strings.cancel) {
                    dismiss()
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(strings.exposeCount(selected.count)) {
                    onExpose(Array(selected))
                    dismiss()
                }
                .disabled(selected.isEmpty)
            }
        }
        .interactiveDismissDisabled(!selected.isEmpty)
    }

    /// The entities that can be exposed, by name, the ones the search finds by name or id.
    private var candidates: [(entityId: String, name: String)] {
        let context = host.context
        return exposure.candidates(entityIds: context.states.all.map(\.entityId))
            .map { (entityId: $0, name: context.entityName($0)) }
            .filter {
                search.isEmpty || $0.name.localizedCaseInsensitiveContains(search)
                    || $0.entityId.localizedCaseInsensitiveContains(search)
            }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    private func toggle(_ entityId: String) {
        if selected.contains(entityId) {
            selected.remove(entityId)
        } else {
            selected.insert(entityId)
        }
    }
}

#Preview {
    NavigationStack {
        DashboardVoiceExposeEntitiesPage(
            host: DashboardVoicePreviewHost(),
            exposure: VoiceExposure(exposed: ExposedEntities(), available: [.assist])
        ) { _ in }
    }
    .environmentObject(DashboardVoicePreviewFixtures.context)
}
