import HADashboardUI
import Shared
import SwiftUI

/// The sources of the history and activity pages on a phone: what is picked, by kind, each with
/// what it stands for and a way to take it out, and the picker that adds more. The frontend's
/// filter pane as a bottom sheet, with its "Show N results" button.
struct NativeHistorySourcesSheet: View {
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
        target.isEmpty ? L10n.NativeHome.History.sources : L10n.NativeHome.History.sourcesCount(resultCount)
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
                    ForEach(NativeTargetChoice.Kind.allCases, id: \.self) { kind in
                        let items = target.items.filter { NativeTargetChoice.Kind.of($0) == kind }
                        if !items.isEmpty {
                            group(kind, items: items)
                        }
                    }
                    Button {
                        isPicking = true
                    } label: {
                        Label(L10n.NativeHome.History.Target.add, systemSymbol: .plus)
                    }
                    .buttonStyle(.secondaryButton)
                }
                .padding(DesignSystem.Spaces.two)
            }
            .safeAreaInset(edge: .bottom) {
                Button(target.isEmpty ? L10n.closeLabel : L10n.NativeHome.History.showResults(resultCount)) {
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
                        .accessibilityLabel(L10n.NativeHome.History.clearFilter)
                    }
                }
            }
            .sheet(isPresented: $isPicking) {
                NativeTargetPicker(context: context, excluded: Set(target.items)) { target.add($0) }
            }
        }
    }

    /// One kind of what is picked, under its name and how many there are.
    private func group(_ kind: NativeTargetChoice.Kind, items: [HistoryTarget.Item]) -> some View {
        VStack(alignment: .leading, spacing: .zero) {
            Text(kind.title)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Color(uiColor: .secondaryLabel))
                .padding(.bottom, DesignSystem.Spaces.one)
            ForEach(items, id: \.self) { item in
                NativeTargetRow(choice: NativeTargetChoice(item: item, context: context)) {
                    if case .entity = item {} else {
                        Text(L10n.NativeHome.History.Target.entitiesCount(entityCount(of: item)))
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
                    .accessibilityLabel(L10n.NativeHome.History.Target.remove)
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
    NativeHistorySourcesSheet(
        target: .constant(HistoryTarget(entityIds: ["light.kitchen"], areaIds: ["living_room"])),
        context: NativeHomeViewModel(server: ServerFixture.standard).context,
        noTargetsText: "No targets selected",
        resultCount: 4
    )
}
