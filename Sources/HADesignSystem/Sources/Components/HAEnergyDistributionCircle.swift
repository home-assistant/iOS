#if !os(watchOS)
import HAIconic
import SwiftUI

/// One node of the energy distribution diagram: an 80pt ring with a glyph over its figures. The
/// `.circle` of the frontend's `hui-energy-distribution-card` — 2px border, 12px text on 12px lines,
/// a 24px icon with 2px under it.
public struct HAEnergyDistributionCircle<Content: View>: View {
    /// The circle's size, the frontend's 80×80.
    public static var diameter: CGFloat { 80 }

    private let icon: MaterialDesignIcons
    private let iconColor: Color?
    private let iconText: String?
    private let borderColor: Color?
    private let content: Content

    /// - Parameters:
    ///   - iconColor: The glyph's colour; the primary text colour when `nil`. Only the low-carbon
    ///     node tints it.
    ///   - iconText: Written beside the glyph: the battery's charge, "NN %".
    ///   - borderColor: The ring's colour. `nil` draws no border, for the home circle when its
    ///     segmented ring takes the border's place.
    ///   - content: The figures under the glyph, one line each.
    public init(
        icon: MaterialDesignIcons,
        iconColor: Color? = nil,
        iconText: String? = nil,
        borderColor: Color?,
        @ViewBuilder content: () -> Content
    ) {
        self.icon = icon
        self.iconColor = iconColor
        self.iconText = iconText
        self.borderColor = borderColor
        self.content = content()
    }

    public var body: some View {
        VStack(spacing: .zero) {
            HStack(spacing: .zero) {
                MaterialDesignIconsImage(icon: icon, size: 24)
                    .foregroundStyle(iconColor ?? Color(uiColor: .label))
                if let iconText {
                    Text(iconText)
                        .font(.system(size: 12))
                        .foregroundStyle(Color(uiColor: .label))
                        .lineLimit(1)
                }
            }
            .padding(.bottom, DesignSystem.Spaces.micro)
            content
                .font(.system(size: 12))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .foregroundStyle(Color(uiColor: .label))
                // `line-height: 12px`: the figures sit tight under each other.
                .frame(minHeight: 12)
        }
        .padding(.horizontal, DesignSystem.Spaces.half)
        .frame(width: Self.diameter, height: Self.diameter)
        .overlay {
            if let borderColor {
                Circle().strokeBorder(borderColor, lineWidth: 2)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    HStack(spacing: DesignSystem.Spaces.two) {
        HAEnergyDistributionCircle(icon: .solarPowerIcon, borderColor: FrontendColors.energySolarColor.color) {
            Text("4.2 kWh")
        }
        HAEnergyDistributionCircle(
            icon: .leafIcon,
            iconColor: FrontendColors.energyNonFossilColor.color,
            borderColor: FrontendColors.energyNonFossilColor.color
        ) {
            Text("1.3 kWh")
        }
        HAEnergyDistributionCircle(
            icon: .transmissionTowerIcon,
            borderColor: FrontendColors.energyGridConsumptionColor.color
        ) {
            Text("← 0 kWh").foregroundStyle(FrontendColors.energyGridReturnColor.color)
            Text("→ 2.7 kWh").foregroundStyle(FrontendColors.energyGridConsumptionColor.color)
        }
    }
    .padding()
}

extension HAEnergyDistributionCircle: FrontendComponent {
    public static var frontendComponentName: String { "hui-energy-distribution-card" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
