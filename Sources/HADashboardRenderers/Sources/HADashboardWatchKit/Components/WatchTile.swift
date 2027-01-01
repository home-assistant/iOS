#if os(watchOS)
import HAIconicKit
import SwiftUI

/// A tile as wide as the screen: an icon, a name and what is said of it.
///
/// As in the browser, there can be two places to tap: the icon, which acts, and the rest, which opens.
/// An icon that acts is in a circle.
struct WatchTile: View {
    @Environment(\.dashboardTheme) private var theme

    let icon: MaterialDesignIcons
    let color: Color
    let primary: String
    var secondary: String?
    /// What is said of a state that may be out of date, for one that may.
    var staleLabel: String?
    var onIconTap: (() -> Void)?
    var onTap: (() -> Void)?

    var body: some View {
        Button {
            (onTap ?? onIconTap)?()
        } label: {
            HStack(spacing: 8) {
                // Room for the icon, which is a button of its own over this one.
                Color.clear
                    .frame(width: WatchDashboardMetrics.iconCircleSize, height: WatchDashboardMetrics.iconCircleSize)
                VStack(alignment: .leading, spacing: 0) {
                    Text(primary)
                        .font(.system(.body, design: .rounded).weight(.medium))
                        .foregroundStyle(theme.color(.primaryText))
                        .lineLimit(2)
                    if let secondary {
                        Text(secondary)
                            .font(.footnote)
                            .foregroundStyle(theme.color(.secondaryText))
                            .lineLimit(1)
                    }
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .padding(8)
            .frame(maxWidth: .infinity, minHeight: WatchDashboardMetrics.tileHeight)
        }
        .modifier(WatchHoldableButtonStyleModifier(isTile: true))
        .disabled(onTap == nil && onIconTap == nil)
        .overlay(alignment: .leading) {
            iconView
                .overlay(alignment: .bottomTrailing) {
                    if let staleLabel {
                        WatchStaleBadge(label: staleLabel)
                    }
                }
                .padding(.leading, 8)
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var iconView: some View {
        let glyph = MaterialIcon(icon: icon)
            .foregroundStyle(color)
            .frame(width: WatchDashboardMetrics.iconCircleSize, height: WatchDashboardMetrics.iconCircleSize)
        if let onIconTap {
            Button(action: onIconTap) {
                glyph
                    .background(color.opacity(0.25), in: Circle())
            }
            .watchHoldableButtonStyle()
        } else {
            glyph
                .allowsHitTesting(false)
        }
    }
}

#Preview {
    ScrollView {
        WatchTile(
            icon: .lightbulbIcon,
            color: .yellow,
            primary: "Ceiling light",
            secondary: "60%",
            onIconTap: {},
            onTap: {}
        )
        WatchTile(
            icon: .thermometerIcon,
            color: .blue,
            primary: "Temperature",
            secondary: "20.5 °C",
            staleLabel: "Out of date"
        )
    }
}
#endif
