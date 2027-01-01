import HADashboardUIKit
import SwiftUI

/// A heading over a part of a page that is no grouped list (a form, a set of buttons), written as
/// a grouped list writes its own: medium, in the secondary colour.
public struct IntegrationSectionHeader: View {
    private let title: String

    public init(_ title: String) {
        self.title = title
    }

    public var body: some View {
        Text(title)
            .haFont(.system(size: 14, weight: .medium))
            .foregroundStyle(.secondary)
            .padding(.leading, DesignSystem.Spaces.oneAndHalf + 1)
            .padding(.top, DesignSystem.Spaces.one)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

#Preview {
    IntegrationSectionHeader("Devices")
        .padding()
}
