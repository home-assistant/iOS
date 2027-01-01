#if os(tvOS)
import SwiftUI

/// One of the circles.
struct TVEnergyNodeView: View {
    @Environment(\.dashboardTheme) private var theme

    let icon: MaterialDesignIcons
    let texts: [String]
    let color: Color
    /// The parts of its edge, for one that has several.
    let ring: [(share: Double, color: Color)]

    var body: some View {
        VStack(spacing: 2) {
            MaterialIcon(icon: icon, size: 40)
                .foregroundStyle(color)
            ForEach(texts, id: \.self) { text in
                Text(text)
                    .font(.system(size: 23, weight: .medium))
                    .foregroundStyle(theme.color(.primaryText))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
        }
        .padding(.horizontal, 12)
        .frame(width: TVEnergyDistributionLayout.radius * 2, height: TVEnergyDistributionLayout.radius * 2)
        .background { Circle().fill(theme.color(.card)) }
        .overlay {
            if ring.isEmpty {
                Circle().strokeBorder(color, lineWidth: 5)
            } else {
                ForEach(ring.indices, id: \.self) { index in
                    let start = ring.prefix(index).reduce(0) { $0 + $1.share }
                    Circle()
                        .inset(by: 4.5)
                        .trim(from: start, to: start + ring[index].share)
                        .stroke(ring[index].color, lineWidth: 9)
                        .rotationEffect(.degrees(-90))
                }
            }
        }
    }
}

#Preview {
    TVEnergyNodeView(icon: .solarPowerIcon, texts: ["4.2 kWh"], color: .orange, ring: [])
        .padding(80)
}
#endif
