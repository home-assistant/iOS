import SwiftUI

/// An amount for each hour of the day, the last one in white.
struct WatchEntityBarsChart: View {
    let series: [Double]
    let color: Color

    var body: some View {
        GeometryReader { proxy in
            let high = max(series.max() ?? 0, .leastNonzeroMagnitude)
            HStack(alignment: .bottom, spacing: 2) {
                ForEach(series.indices, id: \.self) { index in
                    Capsule()
                        .fill(index == series.count - 1 ? Color.white : color)
                        .frame(height: max(4, proxy.size.height * CGFloat(series[index] / high)))
                }
            }
            .frame(maxHeight: .infinity, alignment: .bottom)
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    WatchEntityBarsChart(series: [0.1, 0.1, 0.5, 0.9, 0.3, 0.4], color: .blue)
        .frame(width: 208, height: 90)
        .background(.black)
}
