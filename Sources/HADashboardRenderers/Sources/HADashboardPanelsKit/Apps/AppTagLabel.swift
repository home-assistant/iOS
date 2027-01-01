import HADashboardUIKit
import SwiftUI

/// A word about an app in a small coloured capsule: that it has an update, or its stage
/// (`supervisor-apps-tag`).
struct AppTagLabel: View {
    enum Variant {
        case brand
        case warning
        case danger
    }

    let label: String
    let icon: MaterialDesignIcons
    let variant: Variant

    private var color: Color {
        switch variant {
        case .brand: .haPrimary
        case .warning: .haWarningColor
        case .danger: .haErrorColor
        }
    }

    var body: some View {
        HStack(spacing: DesignSystem.Spaces.half) {
            MaterialDesignIconsImage(icon: icon, size: 14)
            Text(label)
                .haFont(.system(size: 12, weight: .medium))
                .lineLimit(1)
        }
        .foregroundStyle(color)
        .padding(.horizontal, DesignSystem.Spaces.one)
        .padding(.vertical, DesignSystem.Spaces.half)
        .background(color.opacity(0.15), in: Capsule())
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    HStack {
        AppTagLabel(label: "Update available", icon: .arrowUpBoldCircleOutlineIcon, variant: .brand)
        AppTagLabel(label: "Experimental", icon: .flaskIcon, variant: .warning)
        AppTagLabel(label: "Deprecated", icon: .alertDecagramOutlineIcon, variant: .danger)
    }
    .padding()
}
