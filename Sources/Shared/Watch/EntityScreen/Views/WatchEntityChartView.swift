import SwiftUI

/// A measurement over its last day: the value on top, the day behind it from edge to edge.
struct WatchEntityChartView: View {
    let chart: WatchEntityChart

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let scale = WatchEntityScreenView.scale(forWidth: size.width)
            ZStack(alignment: .bottom) {
                Color.black
                if chart.isTotal {
                    WatchEntityBarsChart(series: chart.series, color: chart.color)
                        .padding(.horizontal, 8)
                        .frame(height: size.height * 0.36)
                        .padding(.bottom, 28 * scale)
                } else {
                    WatchEntitySparkline(series: chart.series, color: chart.color)
                        .frame(height: size.height * 0.48)
                }
                footer
                    .font(.system(size: 14 * scale, weight: .semibold))
                    .padding(.horizontal, 22 * scale)
                    .padding(.bottom, 9 * scale)
                header(scale: scale)
                    .padding(.horizontal, 14 * scale)
                    .frame(width: size.width, height: size.height, alignment: .topLeading)
                    .offset(y: 50 * scale)
            }
            .foregroundStyle(.white)
        }
        .ignoresSafeArea()
    }

    private func header(scale: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: -4 * scale) {
            HStack(alignment: .firstTextBaseline, spacing: 3 * scale) {
                Text(verbatim: chart.value).font(.system(size: 66 * scale, weight: .medium)).tracking(-1.5)
                if let unit = chart.unit {
                    Text(verbatim: unit).font(.system(size: 24 * scale, weight: .medium)).opacity(0.55)
                }
                Spacer(minLength: 0)
                if let icon = chart.icon {
                    WatchEntityIcon(icon: icon, size: 30 * scale).foregroundStyle(chart.color)
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            if let warning = chart.warning {
                Label {
                    Text(verbatim: warning)
                } icon: {
                    Image(systemSymbol: .exclamationmarkTriangleFill)
                }
                .font(.system(size: 14 * scale, weight: .semibold))
                .foregroundStyle(.orange)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var footer: some View {
        HStack(spacing: 8) {
            if let low = chart.low {
                Label { Text(verbatim: low) } icon: { Image(systemSymbol: .arrowDown).imageScale(.small) }
            }
            if let high = chart.high {
                Label { Text(verbatim: high) } icon: { Image(systemSymbol: .arrowUp).imageScale(.small) }
            }
            Spacer(minLength: 0)
            if !chart.series.isEmpty {
                Text(verbatim: chart.span).opacity(0.7)
            }
        }
        .labelStyle(.titleAndIcon)
        .lineLimit(1)
    }
}

#Preview {
    WatchEntityChartView(chart: .init(
        icon: .thermometerIcon,
        value: "21.4",
        unit: "°C",
        series: [19, 18, 18.5, 20, 22, 21.5],
        low: "18",
        high: "22",
        span: "24h",
        color: .blue
    ))
    .frame(width: 208, height: 248)
}
