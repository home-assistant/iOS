#if os(tvOS)
import SwiftUI

/// Which colour is which, and what each reads now.
struct TVGraphLegend: View {
    @Environment(\.dashboardTheme) private var theme

    let items: [TVGraph.LegendItem]
    var isLine = true

    var body: some View {
        TVFlowLayout(spacing: 28, lineSpacing: 10) {
            ForEach(items) { item in
                HStack(spacing: 11) {
                    RoundedRectangle(cornerRadius: isLine ? 3 : 5, style: .continuous)
                        .fill(item.color)
                        .frame(width: isLine ? 22 : 18, height: isLine ? 6 : 18)
                    Text(item.name)
                        .foregroundStyle(theme.color(.primaryText))
                    if let value = item.value {
                        Text(value)
                            .foregroundStyle(theme.color(.secondaryText))
                    }
                }
                .font(.system(size: 23))
                .lineLimit(1)
            }
        }
    }
}

#Preview {
    TVGraphLegend(items: [
        TVGraph.LegendItem(id: "a", name: "Living room", color: .blue, value: "21.4 °C"),
        TVGraph.LegendItem(id: "b", name: "Kitchen", color: .yellow, value: "19.1 °C"),
    ])
    .padding(80)
}
#endif
