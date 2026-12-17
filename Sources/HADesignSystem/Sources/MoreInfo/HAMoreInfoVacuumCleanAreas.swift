#if !os(watchOS)
import HAIconic
import SwiftUI

/// The areas a vacuum can be sent to clean, to pick from in an order and start: the SwiftUI
/// counterpart of the frontend's `ha-more-info-view-vacuum-clean-areas`.
///
/// It fills the screen it is on: the areas scroll, and the button that starts stays at the
/// bottom.
public struct HAMoreInfoVacuumCleanAreas: View {
    private let sections: [HAMoreInfoVacuumAreaSection]
    private let selection: [String]
    private let orderHint: String
    private let startTitle: String
    private let onToggle: (HAMoreInfoVacuumArea) -> Void
    private let onStart: () -> Void

    /// `.area-grid`: as many columns as fit cards at least this wide.
    private static let cardMinWidth: CGFloat = 120

    /// - Parameters:
    ///   - selection: the ids of the areas picked, in the order they are to be cleaned in.
    ///   - orderHint: the line under the areas that says the order they are picked in counts.
    public init(
        sections: [HAMoreInfoVacuumAreaSection],
        selection: [String],
        orderHint: String,
        startTitle: String,
        onToggle: @escaping (HAMoreInfoVacuumArea) -> Void,
        onStart: @escaping () -> Void
    ) {
        self.sections = sections
        self.selection = selection
        self.orderHint = orderHint
        self.startTitle = startTitle
        self.onToggle = onToggle
        self.onStart = onStart
    }

    public var body: some View {
        VStack(spacing: .zero) {
            ScrollView {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                    ForEach(sections) { section in
                        self.section(section)
                    }
                    Text(orderHint)
                        .font(.system(size: 12))
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                }
                .padding(DesignSystem.Spaces.two)
            }
            // `.footer`: the button that starts, at the end of the bar.
            HAMoreInfoFooter {
                Spacer(minLength: .zero)
                Button(selection.isEmpty ? startTitle : "\(startTitle) (\(selection.count))", action: onStart)
                    .buttonStyle(.haCompact())
                    .disabled(selection.isEmpty)
            }
        }
    }

    private func section(_ section: HAMoreInfoVacuumAreaSection) -> some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            if let title = section.title {
                HStack(spacing: DesignSystem.Spaces.one) {
                    if let icon = section.icon {
                        MaterialDesignIconsImage(icon: icon, size: 20)
                    }
                    Text(title)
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
                ForEach(section.areas) { area in
                    HAMoreInfoVacuumAreaCard(area: area, order: selection.firstIndex(of: area.id).map { $0 + 1 }) {
                        HADesignSystemEnvironment.current.playHaptic(.tap)
                        onToggle(area)
                    }
                }
            }
        }
    }
}

#Preview {
    HAMoreInfoVacuumCleanAreas(
        sections: [
            HAMoreInfoVacuumAreaSection(id: "ground", title: "Ground", icon: .homeFloor0Icon, areas: [
                HAMoreInfoVacuumArea(id: "kitchen", name: "Kitchen", icon: .stoveIcon),
                HAMoreInfoVacuumArea(id: "living", name: "Living room", icon: .sofaIcon),
            ]),
            HAMoreInfoVacuumAreaSection(id: "other", title: "Other areas", areas: [
                HAMoreInfoVacuumArea(id: "garage", name: "Garage"),
            ]),
        ],
        selection: ["living"],
        orderHint: "Areas are cleaned in the order you pick them.",
        startTitle: "Start cleaning",
        onToggle: { _ in },
        onStart: {}
    )
}

extension HAMoreInfoVacuumCleanAreas: FrontendComponent {
    public static var frontendComponentName: String { "ha-more-info-view-vacuum-clean-areas" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
