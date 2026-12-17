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

    /// `.area-grid`: as many columns as fit cards at least this wide.
    private static let cardMinWidth: CGFloat = 120
    private static let emptyIconSize: CGFloat = 48
    private static let emptyMaxWidth: CGFloat = 420

    var body: some View {
        let isAdmin = context.hass.user?.isAdmin == true
        let sections = mappedAreaIds.map { VacuumCleanAreas.sections(mappedAreaIds: $0, hass: context.hass) }
        VStack(spacing: .zero) {
            ScrollView {
                if let sections {
                    if sections.isEmpty {
                        empty(isAdmin: isAdmin)
                    } else {
                        VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                            ForEach(sections) { section in
                                self.section(section, showsLabel: sections.count > 1)
                            }
                            Text(context.strings.vacuumCleanAreasOrderHint)
                                .font(.system(size: 12))
                                .foregroundStyle(Color(uiColor: .secondaryLabel))
                                .multilineTextAlignment(.center)
                                .frame(maxWidth: .infinity)
                        }
                        .padding(DesignSystem.Spaces.two)
                    }
                } else {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .padding(DesignSystem.Spaces.four)
                }
            }
            if sections?.isEmpty == false {
                footer
            }
        }
        .background(Color.haCardBackground.ignoresSafeArea())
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

    private func section(_ section: VacuumCleanAreas.Section, showsLabel: Bool) -> some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            if showsLabel {
                HStack(spacing: DesignSystem.Spaces.one) {
                    if let floor = section.floor {
                        MaterialDesignIconsImage(
                            icon: MaterialDesignIcons(serversideValueNamed: floor.displayIcon, fallback: .homeIcon),
                            size: 20
                        )
                    }
                    Text(section.floor?.name ?? context.strings.vacuumOtherAreas)
                        .font(.system(size: 14, weight: .medium))
                }
                .foregroundStyle(Color(uiColor: .secondaryLabel))
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isHeader)
            }
            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: Self.cardMinWidth), spacing: DesignSystem.Spaces.oneAndHalf)],
                spacing: DesignSystem.Spaces.oneAndHalf
            ) {
                ForEach(section.areas, id: \.areaId) { area in
                    DashboardMoreInfoVacuumAreaCard(
                        area: area,
                        order: selection.firstIndex(of: area.areaId).map { $0 + 1 }
                    ) {
                        HADesignSystemEnvironment.current.playHaptic(.tap)
                        selection = VacuumCleanAreas.toggling(area.areaId, in: selection)
                    }
                }
            }
        }
    }

    /// `.footer`: the button that starts, at the end of a bar over a line.
    private var footer: some View {
        HStack {
            Spacer(minLength: .zero)
            Button {
                context.perform(.performAction(VacuumCleanAreas.call(entityId: entityId, areaIds: selection)))
                HADesignSystemEnvironment.current.playHaptic(.tap)
                selection = []
                dismiss()
            } label: {
                Text(
                    selection.isEmpty
                        ? context.strings.vacuumStartCleaningAreas
                        : "\(context.strings.vacuumStartCleaningAreas) (\(selection.count))"
                )
            }
            .buttonStyle(.haCompact())
            .disabled(selection.isEmpty)
        }
        .padding(DesignSystem.Spaces.two)
        .frame(maxWidth: .infinity)
        .background(Color.haCardBackground.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color.haDivider)
                .frame(height: DesignSystem.Border.Width.default)
        }
    }

    /// `.empty`: nothing is mapped, and who can do something about it.
    private func empty(isAdmin: Bool) -> some View {
        VStack(spacing: .zero) {
            MaterialDesignIconsImage(icon: .textureBoxIcon, size: Self.emptyIconSize)
            Text(context.strings.vacuumNoAreasHeader)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(Color(uiColor: .label))
                .padding(.top, DesignSystem.Spaces.oneAndHalf)
                .padding(.bottom, DesignSystem.Spaces.one)
            Text(isAdmin ? context.strings.vacuumNoAreasText : context.strings.vacuumNoAreasTextNonAdmin)
                .font(.system(size: 14))
                .multilineTextAlignment(.center)
                .padding(.bottom, DesignSystem.Spaces.two)
            if isAdmin {
                Button {
                    context.perform(.unavailable(.vacuumAreaMapping))
                } label: {
                    HStack(spacing: DesignSystem.Spaces.one) {
                        MaterialDesignIconsImage(icon: .cogOutlineIcon, size: 18)
                        Text(context.strings.vacuumConfigure)
                    }
                }
                .buttonStyle(.haCompact(.brand, appearance: .plain))
            }
        }
        .foregroundStyle(Color(uiColor: .secondaryLabel))
        .padding(.vertical, DesignSystem.Spaces.four)
        .padding(.horizontal, DesignSystem.Spaces.two)
        .frame(maxWidth: Self.emptyMaxWidth)
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    NavigationStack {
        DashboardMoreInfoVacuumCleanAreasScreen(entityId: "vacuum.robot")
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
