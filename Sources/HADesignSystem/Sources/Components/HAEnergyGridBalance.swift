#if !os(watchOS)
import HAIconic
import SwiftUI

/// Energy imported from the grid against energy exported to it, as the frontend's
/// `hui-energy-grid-balance-card` draws it: a tile row with a grey transmission tower, the card's
/// title and the sum `imported - exported = net` in the grid colours, and under it a 42pt bar that
/// grows from a centre tick — exports to the left in the return colour, imports to the right in the
/// consumption colour, both at 30%, with the net laid over them in full colour on its side.
public struct HAEnergyGridBalance: View {
    @Environment(\.accessibilityReduceMotion) private var reducesMotion
    private let title: String
    private let imported: Double
    private let exported: Double
    private let importedText: String
    private let exportedText: String
    private let netText: String
    private let importedTooltip: String?
    private let exportedTooltip: String?
    private let netTooltip: String?

    /// - Parameters:
    ///   - title: The card's title or "Grid energy balance".
    ///   - imported: Energy imported, which sizes the bars with `exported`.
    ///   - importedText: `imported` with its unit, e.g. "2.7 kWh".
    ///   - netText: `imported − exported` with its sign and unit.
    ///   - importedTooltip: "Total energy imported: 2.7 kWh", on a tap of the figure or its bar.
    ///   - netTooltip: "Net energy imported: …" or "Net energy exported: …".
    public init(
        title: String,
        imported: Double,
        exported: Double,
        importedText: String,
        exportedText: String,
        netText: String,
        importedTooltip: String? = nil,
        exportedTooltip: String? = nil,
        netTooltip: String? = nil
    ) {
        self.title = title
        self.imported = imported
        self.exported = exported
        self.importedText = importedText
        self.exportedText = exportedText
        self.netText = netText
        self.importedTooltip = importedTooltip
        self.exportedTooltip = exportedTooltip
        self.netTooltip = netTooltip
    }

    private var net: Double { imported - exported }
    private var isConsumption: Bool { net >= 0 }
    private var maximum: Double { max(imported, exported) }

    private func fraction(_ value: Double) -> CGFloat {
        maximum > 0 ? CGFloat(abs(value) / maximum) : 0
    }

    public var body: some View {
        let consumption = FrontendColors.energyGridConsumptionColor.color
        let returned = FrontendColors.energyGridReturnColor.color
        let radius = DesignSystem.CornerRadius.oneAndHalf
        let animation: Animation? = reducesMotion ? nil : .easeInOut(duration: 0.15)

        HACard {
            VStack(spacing: .zero) {
                HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                    HATileIcon(
                        icon: .transmissionTowerIcon,
                        color: FrontendColors.greyColor.color,
                        showsBackground: false
                    )
                    VStack(alignment: .leading, spacing: .zero) {
                        Text(title)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(Color(uiColor: .label))
                            .lineLimit(1)
                            .frame(minHeight: 20)
                        FlowLayout(spacing: .zero) {
                            Text(importedText)
                                .foregroundStyle(consumption)
                                .haEnergyTooltip(importedTooltip)
                            Text(verbatim: " - ")
                                .foregroundStyle(Color(uiColor: .secondaryLabel))
                            Text(exportedText)
                                .foregroundStyle(returned)
                                .haEnergyTooltip(exportedTooltip)
                            Text(verbatim: " = ")
                                .foregroundStyle(Color(uiColor: .secondaryLabel))
                            Text(netText)
                                .foregroundStyle(isConsumption ? consumption : returned)
                                .haEnergyTooltip(netTooltip)
                        }
                        .font(.system(size: 12))
                        .frame(minHeight: 16)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(DesignSystem.Spaces.oneAndHalf)

                HStack(spacing: .zero) {
                    // Export half: bars grow from the centre outwards, to the left.
                    GeometryReader { proxy in
                        ZStack(alignment: .trailing) {
                            Color.clear
                            returned.opacity(0.3)
                                .frame(width: proxy.size.width * fraction(exported))
                                .haEnergyTooltip(exportedTooltip)
                            if !isConsumption {
                                returned
                                    .frame(width: proxy.size.width * fraction(net))
                                    .haEnergyTooltip(netTooltip)
                            }
                        }
                        // The rounded border is drawn a radius wider than the half and cut at the
                        // centre, which leaves its inner side open as `border-right: none` does.
                        .clipShape(RoundedRectangle(cornerRadius: radius).size(
                            width: proxy.size.width + radius,
                            height: proxy.size.height
                        ))
                        .overlay(alignment: .leading) {
                            RoundedRectangle(cornerRadius: radius)
                                .strokeBorder(returned.opacity(0.3), lineWidth: 1)
                                .frame(width: proxy.size.width + radius)
                        }
                        .clipped()
                    }
                    // Import half, the mirror image.
                    GeometryReader { proxy in
                        ZStack(alignment: .leading) {
                            Color.clear
                            consumption.opacity(0.3)
                                .frame(width: proxy.size.width * fraction(imported))
                                .haEnergyTooltip(importedTooltip)
                            if isConsumption {
                                consumption
                                    .frame(width: proxy.size.width * fraction(net))
                                    .haEnergyTooltip(netTooltip)
                            }
                        }
                        .clipShape(RoundedRectangle(cornerRadius: radius).offset(x: -radius).size(
                            width: proxy.size.width + radius,
                            height: proxy.size.height
                        ))
                        .overlay(alignment: .trailing) {
                            RoundedRectangle(cornerRadius: radius)
                                .strokeBorder(consumption.opacity(0.3), lineWidth: 1)
                                .frame(width: proxy.size.width + radius)
                        }
                        .clipped()
                    }
                }
                .animation(animation, value: imported)
                .animation(animation, value: exported)
                .frame(height: 42)
                .overlay {
                    // The centre tick, 2pt wide, standing 6pt proud of the bar at both ends.
                    Color(uiColor: .label)
                        .frame(width: 2, height: 42 + 12)
                        .allowsHitTesting(false)
                }
                .padding(.horizontal, DesignSystem.Spaces.oneAndHalf)
                .padding(.bottom, DesignSystem.Spaces.two)
                .environment(\.layoutDirection, .leftToRight)
            }
        }
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HAEnergyGridBalance(
            title: "Grid energy balance",
            imported: 2.7,
            exported: 0,
            importedText: "2.7 kWh",
            exportedText: "0 kWh",
            netText: "2.7 kWh",
            importedTooltip: "Total energy imported: 2.7 kWh",
            exportedTooltip: "Total energy exported: 0 kWh",
            netTooltip: "Net energy imported: 2.7 kWh"
        )
        HAEnergyGridBalance(
            title: "Grid energy balance",
            imported: 3.1,
            exported: 7.4,
            importedText: "3.1 kWh",
            exportedText: "7.4 kWh",
            netText: "-4.3 kWh"
        )
    }
    .padding(DesignSystem.Spaces.one)
    .background(Color.haNeutralQuietFill)
}

extension HAEnergyGridBalance: FrontendComponent {
    public static var frontendComponentName: String { "hui-energy-grid-balance-card" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
