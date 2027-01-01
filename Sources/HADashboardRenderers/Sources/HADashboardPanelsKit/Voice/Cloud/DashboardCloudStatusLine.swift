import HADashboardUIKit
import SwiftUI

/// How a feature of Cloud stands, behind a coloured dot: the `status-line` of the frontend's
/// account page.
struct DashboardCloudStatusLine: View {
    let dot: CloudStatusDot
    let text: String

    private var color: Color {
        switch dot {
        case .enabled: .haSuccessColor
        case .warning: .haWarningColor
        case .disabled: .haDisabledText
        }
    }

    var body: some View {
        HStack(spacing: DesignSystem.Spaces.half + DesignSystem.Spaces.micro) {
            Circle()
                .fill(color)
                .frame(width: DesignSystem.Spaces.one, height: DesignSystem.Spaces.one)
            Text(text)
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    VStack(alignment: .leading) {
        DashboardCloudStatusLine(dot: .enabled, text: "On")
        DashboardCloudStatusLine(dot: .warning, text: "Preparing")
        DashboardCloudStatusLine(dot: .disabled, text: "Off")
    }
    .padding()
}
