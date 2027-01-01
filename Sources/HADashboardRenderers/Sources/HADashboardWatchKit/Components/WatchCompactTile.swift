#if os(watchOS)
import HAIconicKit
import SwiftUI

/// A tile half the width of the screen, for what leads somewhere: its icon over its name.
struct WatchCompactTile: View {
    @Environment(\.dashboardTheme) private var theme

    let icon: MaterialDesignIcons
    let color: Color
    let primary: String
    var secondary: String?
    /// What is said of a state that may be out of date, for one that may.
    var staleLabel: String?
    /// Gives the whole tile the colour of its icon, for what asks for attention.
    var isHighlighted = false
    var onTap: (() -> Void)?

    var body: some View {
        Button {
            onTap?()
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                MaterialIcon(icon: icon)
                    .foregroundStyle(color)
                    .overlay(alignment: .bottomTrailing) {
                        if let staleLabel {
                            WatchStaleBadge(label: staleLabel)
                                .offset(x: 4, y: 4)
                        }
                    }
                Spacer(minLength: 0)
                VStack(alignment: .leading, spacing: 0) {
                    Text(primary)
                        .font(.system(.footnote, design: .rounded).weight(.semibold))
                        .foregroundStyle(theme.color(.primaryText))
                        .lineLimit(2)
                        .minimumScaleFactor(0.85)
                    if let secondary {
                        Text(secondary)
                            .font(.caption2)
                            .foregroundStyle(theme.color(.secondaryText))
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                    }
                }
            }
            .multilineTextAlignment(.leading)
            .padding(10)
            .frame(
                maxWidth: .infinity,
                minHeight: WatchDashboardMetrics.compactTileHeight,
                maxHeight: .infinity,
                alignment: .leading
            )
        }
        .buttonStyle(WatchTileButtonStyle(tint: isHighlighted ? color : nil))
        .disabled(onTap == nil)
    }
}

#Preview {
    HStack {
        WatchCompactTile(icon: .sofaIcon, color: .blue, primary: "Living room", secondary: "20.5 °C", onTap: {})
        WatchCompactTile(icon: .lightbulbGroupIcon, color: .yellow, primary: "Lights", secondary: "2 on", onTap: {})
    }
    .fixedSize(horizontal: false, vertical: true)
}
#endif
