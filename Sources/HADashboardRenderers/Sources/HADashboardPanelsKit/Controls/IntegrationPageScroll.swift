import HADashboardUIKit
import SwiftUI

/// What a page of an integration's panel is laid out in: a column of the design system's lists,
/// alerts and fields that scrolls, with the frontend's gutters.
public struct IntegrationPageScroll<Content: View>: View {
    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                content
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollDismissesKeyboard(.interactively)
        .haFormGround()
    }
}

#Preview {
    IntegrationPageScroll {
        HAGroupedList(header: "Network") {
            HAListItemValue(label: "Channel", value: "15")
        }
    }
}
