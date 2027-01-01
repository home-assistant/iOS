import HADashboardUIKit
import SwiftUI

/// The icon of a row of the registries' pages: a Material Design icon in the frontend's secondary
/// colour, or in the colour the item was given.
struct DashboardConfigIcon: View {
    static let size: CGFloat = 30

    let icon: MaterialDesignIcons
    var color: Color?

    /// An icon the server names (`mdi:sofa`), else the fallback.
    init(named name: String?, fallback: MaterialDesignIcons, color: Color? = nil) {
        self.icon = name.map { MaterialDesignIcons(serversideValueNamed: $0, fallback: fallback) } ?? fallback
        self.color = color
    }

    init(icon: MaterialDesignIcons, color: Color? = nil) {
        self.icon = icon
        self.color = color
    }

    var body: some View {
        MaterialDesignIconsImage(icon: icon, size: Self.size * 0.8)
            .haTextStyle(.secondary, unless: color)
            .frame(width: Self.size, height: Self.size)
            .accessibilityHidden(true)
    }
}

#Preview {
    DashboardConfigIcon(named: "mdi:sofa", fallback: .textureBoxIcon)
}
