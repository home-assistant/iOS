import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The strategies a section can be filled by (`hui-section-strategy-picker`), each with what it makes
/// of this home.
struct DashboardSectionStrategyPicker: View {
    @EnvironmentObject private var model: DashboardEditorModel
    @EnvironmentObject private var context: DashboardContext
    let onPick: (DashboardSectionStrategyType) -> Void

    /// How much of what a strategy makes is shown.
    private static let previewHeight: CGFloat = 220

    var body: some View {
        ScrollView {
            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: 300), spacing: DesignSystem.Spaces.two, alignment: .top)],
                spacing: DesignSystem.Spaces.two
            ) {
                ForEach(types, id: \.self) { type in
                    Button {
                        onPick(type)
                    } label: {
                        choice(type)
                    }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(text(type, "name"))
                    .accessibilityHint(text(type, "description"))
                    .accessibilityAddTraits(.isButton)
                }
            }
            .padding(DesignSystem.Spaces.two)
        }
        .navigationTitle(context.strings.form.words.text("select_section_strategy.header"))
        .navigationBarTitleDisplayMode(.inline)
    }

    /// The commonly used controls need the server to say which these are.
    private var types: [DashboardSectionStrategyType] {
        DashboardSectionStrategyType.builtIn.filter {
            $0 != .commonControls || context.hass.components.contains("usage_prediction")
        }
    }

    private func text(_ type: DashboardSectionStrategyType, _ key: String) -> String {
        context.strings.form.words.text("section_strategy.\(type.rawValue).\(key)")
    }

    private func choice(_ type: DashboardSectionStrategyType) -> some View {
        HACard {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                Text(text(type, "name"))
                    .haFont(.headline)
                Text(text(type, "description"))
                    .haFont(.subheadline)
                    .haTextStyle(.secondary)
                preview(type)
                    .frame(maxWidth: .infinity)
                    .frame(height: Self.previewHeight, alignment: .top)
                    .clipped()
                    .allowsHitTesting(false)
            }
            .multilineTextAlignment(.leading)
            .padding(DesignSystem.Spaces.two)
        }
        .contentShape(Rectangle())
    }

    @ViewBuilder
    private func preview(_ type: DashboardSectionStrategyType) -> some View {
        let generator = DashboardSectionGenerator(context: context)
        if let section = generator.drawn(["strategy": generator.stub(type)]) {
            DashboardSectionPreview(section: section)
        }
    }
}

#Preview {
    NavigationStack {
        DashboardSectionStrategyPicker { _ in }
    }
    .dashboardEditorPreview()
}
