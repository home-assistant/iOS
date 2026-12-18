#if !os(watchOS)
import HAIconic
import SwiftUI

/// The legend under the frontend's charts (`ha-chart-base`): a centred, wrapping row of series,
/// each a check-circle in the series' colour — an empty circle once hidden — then its name and an
/// optional figure in the secondary colour. A tap on the circle hides or shows the series, a long
/// press shows that series alone (and everything again on a second long press), and a tap on the
/// name is handed back, which the energy cards answer with the meter's details.
///
/// The hidden set is a binding so the chart above can leave the hidden series out; any chart can
/// sit over it.
public struct HAEnergyChartLegend: View {
    private let items: [HAEnergyChartLegendItem]
    @Binding private var hidden: Set<String>
    private let onLabelTap: ((HAEnergyChartLegendItem) -> Void)?

    public init(
        items: [HAEnergyChartLegendItem],
        hidden: Binding<Set<String>>,
        onLabelTap: ((HAEnergyChartLegendItem) -> Void)? = nil
    ) {
        self.items = items
        _hidden = hidden
        self.onLabelTap = onLabelTap
    }

    public var body: some View {
        FlowLayout(spacing: DesignSystem.Spaces.one, centersRows: true) {
            ForEach(items) { item in
                let isHidden = hidden.contains(item.id)
                HStack(spacing: .zero) {
                    MaterialDesignIconsImage(icon: isHidden ? .circleOutlineIcon : .checkCircleIcon, size: 18)
                        .foregroundStyle(isHidden ? Color(uiColor: .secondaryLabel) : item.color)
                        // A touch target the height of the row, tight to its own name.
                        .padding(.vertical, 11)
                        .padding(.leading, 11)
                        .padding(.trailing, DesignSystem.Spaces.half)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if isHidden {
                                hidden.remove(item.id)
                            } else {
                                hidden.insert(item.id)
                            }
                        }
                        .onLongPressGesture {
                            let others = Set(items.map(\.id)).subtracting([item.id])
                            hidden = hidden == others ? [] : others
                        }
                        .accessibilityLabel(Text(item.name))
                        .accessibilityAddTraits(isHidden ? .isButton : [.isButton, .isSelected])
                    Text(item.name)
                        .foregroundStyle(isHidden ? Color(uiColor: .secondaryLabel) : Color(uiColor: .label))
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .onTapGesture {
                            if item.isLabelTappable {
                                onLabelTap?(item)
                            }
                        }
                    if let value = item.value {
                        Text(value)
                            .foregroundStyle(Color(uiColor: .secondaryLabel))
                            .lineLimit(1)
                            .fixedSize()
                            .padding(.leading, DesignSystem.Spaces.half)
                    }
                }
                .font(.system(size: 12))
                .frame(maxWidth: items.count > 1 ? (item.value == nil ? 220 : 300) : nil, alignment: .leading)
                .frame(height: 40)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, DesignSystem.Spaces.oneAndHalf)
    }
}

#Preview {
    VStack {
        HAEnergyChartLegend(
            items: [
                .init(
                    id: "in",
                    name: "Agent battery in",
                    color: FrontendColors.energyBatteryInColor.color.opacity(0.5)
                ),
                .init(
                    id: "export",
                    name: "Agent grid export",
                    color: FrontendColors.energyGridReturnColor.color.opacity(0.5)
                ),
                .init(id: "solar", name: "Solar", color: FrontendColors.energySolarColor.color.opacity(0.5)),
                .init(
                    id: "out",
                    name: "Agent battery out",
                    color: FrontendColors.energyBatteryOutColor.color.opacity(0.5)
                ),
                .init(
                    id: "import",
                    name: "Agent grid import",
                    color: FrontendColors.energyGridConsumptionColor.color.opacity(0.5)
                ),
            ],
            hidden: .constant(["solar"])
        )
        HAEnergyChartLegend(
            items: [
                .init(id: "fridge", name: "Fridge", color: FrontendColors.color2.color.opacity(0.5), value: "0.18 kWh"),
                .init(id: "washer", name: "Washer", color: FrontendColors.color1.color.opacity(0.5), value: "0.07 kWh"),
            ],
            hidden: .constant([])
        )
    }
    .frame(width: 370)
    .padding()
}

extension HAEnergyChartLegend: FrontendComponent {
    public static var frontendComponentName: String { "ha-chart-base" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
