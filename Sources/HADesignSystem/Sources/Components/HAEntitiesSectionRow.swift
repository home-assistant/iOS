#if !os(watchOS)
import SwiftUI

/// The row that starts a group in a list of entities: a rule, and the group's name under it in
/// the primary colour where it has one. The frontend's `hui-section-row`.
public struct HAEntitiesSectionRow: View {
    private let label: String?

    public init(label: String? = nil) {
        self.label = label
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            Divider()
            if let label, !label.isEmpty {
                Text(label)
                    .font(DesignSystem.Font.subheadline.weight(.medium))
                    .foregroundStyle(Color.haPrimary)
                    .accessibilityAddTraits(.isHeader)
            }
        }
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HAEntitiesSectionRow(label: "Upstairs")
        HAEntitiesSectionRow()
    }
    .padding()
}

extension HAEntitiesSectionRow: FrontendComponent {
    public static var frontendComponentName: String { "hui-section-row" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
