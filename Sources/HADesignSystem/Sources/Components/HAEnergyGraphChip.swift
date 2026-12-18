#if !os(watchOS)
import SwiftUI

/// A figure in the header of an energy graph card — the period's total, its cost — in a
/// hairline-bordered rounded box. The frontend's `hui-energy-graph-chip`: medium 14pt text,
/// 4×8 padding, an 8pt radius, the divider colour as border, and a tooltip on tap.
public struct HAEnergyGraphChip: View {
    private let text: String
    private let tooltip: String?

    /// - Parameter tooltip: What a tap shows, e.g. "Total consumed 2.82 kWh".
    public init(_ text: String, tooltip: String? = nil) {
        self.text = text
        self.tooltip = tooltip
    }

    public var body: some View {
        Text(text)
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(Color(uiColor: .label))
            .lineLimit(1)
            .padding(.vertical, DesignSystem.Spaces.half)
            .padding(.horizontal, DesignSystem.Spaces.one)
            .overlay {
                RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.one)
                    .strokeBorder(Color.haDivider, lineWidth: 1)
            }
            .haEnergyTooltip(tooltip)
    }
}

#Preview {
    HStack {
        HAEnergyGraphChip("2.82 kWh", tooltip: "Total consumed 2.82 kWh")
        HAEnergyGraphChip("€0.84")
    }
    .padding()
}

extension HAEnergyGraphChip: FrontendComponent {
    public static var frontendComponentName: String { "hui-energy-graph-chip" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
