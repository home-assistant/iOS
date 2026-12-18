import HADashboardUI
import SwiftUI

/// The sources of the history and activity pages on a phone: what is picked, by kind, each with
/// what it stands for and a way to take it out, and the picker that adds more. The frontend's
/// filter pane as a bottom sheet, with its "Show N results" button.
struct DashboardHistorySourcesSheet: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    @Binding var target: HistoryTarget
    let context: DashboardContext
    /// What is said while nothing is picked: the history's "No targets selected", the activity's
    /// "Showing all activity…".
    let noTargetsText: String
    /// How many entities what is picked stands for.
    let resultCount: Int
    @State private var isPicking = false

    private var title: String {
        target.isEmpty ? strings.historySources : strings.historySourcesCount(resultCount)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                    if target.isEmpty {
                        Text(noTargetsText)
                            .font(.system(size: 14))
                            .foregroundStyle(Color(uiColor: .secondaryLabel))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, DesignSystem.Spaces.three)
                            .frame(maxWidth: .infinity, minHeight: 92)
                            .background(
                                RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.two)
                                    .fill(Color.haNeutralQuietFill)
                            )
                    }
                    ForEach(DashboardTargetChoice.Kind.allCases, id: \.self) { kind in
                        let items = target.items.filter { DashboardTargetChoice.Kind.of($0) == kind }
                        if !items.isEmpty {
                            group(kind, items: items)
                        }
                    }
                    Button {
                        isPicking = true
                    } label: {
                        Label(strings.historyTargetAdd, systemSymbol: .plus)
                    }
                    .buttonStyle(.secondaryButton)
                }
                .padding(DesignSystem.Spaces.two)
            }
            .safeAreaInset(edge: .bottom) {
                Button(target.isEmpty ? strings.closeLabel : strings.historyShowResults(resultCount)) {
                    dismiss()
                }
                .buttonStyle(.primaryButton)
                .padding(DesignSystem.Spaces.two)
                .background(.bar)
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if !target.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            target = HistoryTarget()
                        } label: {
                            MaterialDesignIconsImage(icon: .filterVariantRemoveIcon, size: 24)
                        }
                        .accessibilityLabel(strings.historyClearFilter)
                    }
                }
            }
            .sheet(isPresented: $isPicking) {
                DashboardTargetPicker(context: context, excluded: Set(target.items)) { target.add($0) }
            }
        }
    }

    /// One kind of what is picked, under its name and how many there are.
    private func group(_ kind: DashboardTargetChoice.Kind, items: [HistoryTarget.Item]) -> some View {
        VStack(alignment: .leading, spacing: .zero) {
            Text(kind.title(strings))
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Color(uiColor: .secondaryLabel))
                .padding(.bottom, DesignSystem.Spaces.one)
            ForEach(items, id: \.self) { item in
                DashboardTargetRow(choice: DashboardTargetChoice(item: item, context: context)) {
                    if case .entity = item {} else {
                        Text(strings.historyTargetEntitiesCount(entityCount(of: item)))
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(Color.haPrimary)
                            .padding(.horizontal, DesignSystem.Spaces.one)
                            .frame(height: 24)
                            .background(Capsule().fill(Color.haPrimary.opacity(0.15)))
                    }
                    Button {
                        target.remove(item)
                    } label: {
                        MaterialDesignIconsImage(icon: .closeIcon, size: 20)
                            .foregroundStyle(Color(uiColor: .secondaryLabel))
                            .frame(width: 40, height: 40)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(strings.historyTargetRemove)
                }
                Rectangle()
                    .fill(Color.haDivider)
                    .frame(height: DesignSystem.Border.Width.default)
            }
        }
    }

    private func entityCount(of item: HistoryTarget.Item) -> Int {
        var single = HistoryTarget()
        single.add(item)
        return single.resolvedEntityIds(in: context.hass) { context.states.entity($0) != nil }.count
    }
}

#Preview {
    DashboardHistorySourcesSheet(
        target: .constant(HistoryTarget(entityIds: ["light.kitchen"], areaIds: ["living_room"])),
        context: DashboardPanelsPreviewHost().context,
        noTargetsText: "No targets selected",
        resultCount: 4
    )
}
