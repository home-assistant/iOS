import SwiftUI

/// The weather now, and the next hours once the forecast has been read.
struct WatchEntityWeatherView: View {
    let weather: WatchEntityWeather

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let scale = WatchEntityScreenView.scale(forWidth: size.width)
            ZStack(alignment: .bottom) {
                LinearGradient(
                    colors: [weather.color, weather.color.opacity(0.55)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .background(.black)
                LinearGradient(colors: [.black.opacity(0.35), .clear], startPoint: .top, endPoint: .bottom)
                    .frame(height: 64 * scale)
                    .frame(maxHeight: .infinity, alignment: .top)
                if !weather.hours.isEmpty {
                    HStack(spacing: 0) {
                        ForEach(weather.hours) { hour in
                            VStack(spacing: 1) {
                                Text(verbatim: hour.time).font(.system(size: 13 * scale, weight: .medium)).opacity(0.75)
                                WatchEntityIcon(icon: hour.icon, size: 22 * scale)
                                Text(verbatim: hour.temperature).font(.system(size: 17 * scale, weight: .semibold))
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    .padding(.vertical, 8 * scale)
                    .background(.black.opacity(0.22), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .padding(.horizontal, 8)
                    .padding(.bottom, 10)
                }
                VStack(alignment: .leading, spacing: -8 * scale) {
                    HStack(alignment: .center, spacing: 6) {
                        Text(verbatim: weather.temperature).font(.system(size: 72 * scale, weight: .medium))
                            .tracking(-2)
                        Spacer(minLength: 0)
                        WatchEntityIcon(icon: weather.icon, size: 60 * scale)
                    }
                    Text(verbatim: weather.condition).font(.system(size: 17 * scale, weight: .medium)).opacity(0.85)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .padding(.horizontal, 16 * scale)
                .frame(width: size.width, height: size.height, alignment: .top)
                .offset(y: 44 * scale)
            }
            .foregroundStyle(.white)
        }
        .ignoresSafeArea()
    }
}

#Preview {
    WatchEntityWeatherView(weather: .init(
        icon: .weatherPartlyCloudyIcon,
        temperature: "12°",
        condition: "Partly cloudy",
        hours: [.init(id: 0, time: "18", icon: .weatherCloudyIcon, temperature: "11°")],
        color: .gray
    ))
    .frame(width: 208, height: 248)
}
