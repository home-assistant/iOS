import SwiftUI

/// The areas a vacuum can be sent to clean, to pick from and start: the app's side of the
/// frontend's `ha-more-info-view-vacuum-clean-areas`.
///
/// The areas are the ones the vacuum's segments were mapped to. Mapping them is a screen of the
/// frontend's with no native version yet: the cog and the empty state's button say so.
struct DashboardMoreInfoVacuumCleanAreasScreen: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dismiss) private var dismiss
    /// The areas the vacuum's segments are mapped to. `nil` while they are read.
    @State private var mappedAreaIds: Set<String>?
    @State private var selection: [String] = []

    let entityId: String

    var body: some View {
        let isAdmin = context.hass.user?.isAdmin == true
        let sections = mappedAreaIds.map { VacuumCleanAreas.sections(mappedAreaIds: $0, hass: context.hass) }
        Group {
            if let sections {
                if sections.isEmpty {
                    ScrollView {
                        // Mapping areas is a screen of the frontend's with no native version yet.
                        HAMoreInfoVacuumNoAreas(
                            header: context.strings.vacuumNoAreasHeader,
                            text: isAdmin ? context.strings.vacuumNoAreasText : context.strings
                                .vacuumNoAreasTextNonAdmin,
                            configureTitle: isAdmin ? context.strings.vacuumConfigure : nil
                        ) {
                            context.perform(.unavailable(.vacuumAreaMapping))
                        }
                    }
                } else {
                    HAMoreInfoVacuumCleanAreas(
                        sections: sections.map { section in
                            HAMoreInfoVacuumAreaSection(
                                id: section.id,
                                // A single group of areas needs no name over it.
                                title: sections.count > 1
                                    ? section.floor?.name ?? context.strings.vacuumOtherAreas
                                    : nil,
                                icon: section.floor.map {
                                    MaterialDesignIcons(serversideValueNamed: $0.displayIcon, fallback: .homeIcon)
                                },
                                areas: section.areas.map { area in
                                    HAMoreInfoVacuumArea(
                                        id: area.areaId,
                                        name: area.name,
                                        icon: area.icon.map {
                                            MaterialDesignIcons(serversideValueNamed: $0, fallback: .textureBoxIcon)
                                        } ?? .textureBoxIcon
                                    )
                                }
                            )
                        },
                        selection: selection,
                        orderHint: context.strings.vacuumCleanAreasOrderHint,
                        startTitle: context.strings.vacuumStartCleaningAreas,
                        onToggle: { selection = VacuumCleanAreas.toggling($0.id, in: selection) },
                        onStart: {
                            context.perform(.performAction(VacuumCleanAreas.call(
                                entityId: entityId,
                                areaIds: selection
                            )))
                            HADesignSystemEnvironment.current.playHaptic(.tap)
                            selection = []
                            dismiss()
                        }
                    )
                }
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .padding(DesignSystem.Spaces.four)
            }
        }
        .haThemedText()
        .haDialogSurface()
        .haThemedNavigationTitle()
        .navigationTitle(context.strings.vacuumCleanAreas)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            // The frontend's header action: to an administrator, for a vacuum with a mapping.
            if isAdmin, let mappedAreaIds,
               VacuumCleanAreas.hasMapping(mappedAreaIds: mappedAreaIds, hass: context.hass) {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        context.perform(.unavailable(.vacuumAreaMapping))
                    } label: {
                        Image(systemSymbol: .gearshape)
                    }
                    .tint(.primary)
                    .accessibilityLabel(context.strings.vacuumConfigureAreaMapping)
                }
            }
        }
        .task(id: entityId) {
            let start = ContinuousClock.now
            let entry = await context.loadEntitySettings(entityId)
            await DashboardPushTransition.settle(since: start)
            mappedAreaIds = VacuumCleanAreas.mappedAreaIds(inEntry: entry)
        }
    }
}

#Preview {
    NavigationStack {
        DashboardMoreInfoVacuumCleanAreasScreen(entityId: "vacuum.robot")
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
