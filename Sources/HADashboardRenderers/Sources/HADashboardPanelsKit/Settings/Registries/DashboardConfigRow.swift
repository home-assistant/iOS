import HADashboardUIKit
import SwiftUI

/// A row of the settings' pages about the home's registries, the way the app's settings list
/// things: an icon, what the item is called, and a line or two about it under its name.
struct DashboardConfigRow<Icon: View, Trailing: View>: View {
    let title: String
    var lines: [String] = []
    /// Disabled or ignored items are drawn faded, as the frontend's tables draw them.
    var isDimmed = false
    @ViewBuilder var icon: Icon
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
            icon
                .frame(width: DashboardConfigIcon.size, height: DashboardConfigIcon.size)
                .opacity(isDimmed ? 0.5 : 1)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .haTextStyle(isDimmed ? .secondary : .primary)
                ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                    Text(line)
                        .haFont(.subheadline)
                        .haTextStyle(.secondary)
                }
            }
            .lineLimit(2)
            Spacer(minLength: .zero)
            trailing
        }
        .haThemedFont()
    }
}

extension DashboardConfigRow where Trailing == EmptyView {
    init(title: String, lines: [String] = [], isDimmed: Bool = false, @ViewBuilder icon: () -> Icon) {
        self.init(title: title, lines: lines, isDimmed: isDimmed, icon: icon) { EmptyView() }
    }
}

#Preview {
    List {
        DashboardConfigRow(title: "Living room", lines: ["2 devices and 5 entities"]) {
            DashboardConfigIcon(icon: .sofaIcon)
        }
        DashboardConfigRow(title: "Old plug", lines: ["Shelly"], isDimmed: true) {
            DashboardIntegrationIcon(domain: "shelly")
        } trailing: {
            Text(verbatim: "Disabled")
                .foregroundStyle(.secondary)
        }
    }
}
