import HADashboardPanelsKit
import SwiftUI

/// A row of a grouped list that says what something is and ends in the control that does it
/// (`ha-list-item-base` with a button, a field or a select in its `end` slot).
struct ZHAActionRow<Control: View>: View {
    private let headline: String
    private let supportingText: String?
    private let control: Control

    init(headline: String, supportingText: String? = nil, @ViewBuilder control: () -> Control) {
        self.headline = headline
        self.supportingText = supportingText
        self.control = control()
    }

    var body: some View {
        HStack(spacing: DesignSystem.Spaces.two) {
            // The frontend's `wrap-headline` and `wrap-supporting-text`: neither is cut short.
            VStack(alignment: .leading, spacing: .zero) {
                Text(headline)
                    .haTextStyle(.primary)
                if let supportingText, !supportingText.isEmpty {
                    Text(supportingText)
                        .haFont(.system(size: 12))
                        .foregroundStyle(.secondary)
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            control
        }
        .haFont(.system(size: 14))
        .padding(.vertical, DesignSystem.Spaces.oneAndHalf)
        .padding(.horizontal, DesignSystem.Spaces.oneAndHalf)
        .frame(maxWidth: .infinity, minHeight: 48)
        .haThemedText()
        .background(Color.haCardBackground)
    }
}

#Preview {
    HAGroupedList {
        ZHAActionRow(headline: "Download backup", supportingText: "Save your Zigbee network configuration to a file") {
            Button("Download") {}
                .buttonStyle(.haCompact())
        }
    }
    .padding()
}
