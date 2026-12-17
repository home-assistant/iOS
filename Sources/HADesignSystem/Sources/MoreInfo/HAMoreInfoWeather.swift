#if !os(watchOS)
import HAIconic
import SwiftUI

/// A weather entity's more-info dialog: the condition and the temperature now, a few readings,
/// and the forecast by day or by hour. The SwiftUI counterpart of the frontend's
/// `more-info-weather`.
public struct HAMoreInfoWeather: View {
    /// One reading under the condition: air pressure, humidity, wind, visibility.
    public struct Reading: Identifiable {
        public let id: String
        public let icon: MaterialDesignIcons
        public let label: String
        public let value: String

        public init(id: String, icon: MaterialDesignIcons, label: String, value: String) {
            self.id = id
            self.icon = icon
            self.label = label
            self.value = value
        }
    }

    /// One step of the forecast: a day, a half of one, or an hour.
    public struct ForecastItem: Identifiable {
        public let id: String
        public let label: String
        public let condition: HAWeatherCondition?
        public let isNight: Bool
        public let temperature: String
        public let low: String?

        /// - Parameters:
        ///   - label: When the step is: a weekday, "Day" or "Night", or a time.
        ///   - temperature: The step's temperature, or its high when it has a low too.
        public init(
            id: String,
            label: String,
            condition: HAWeatherCondition?,
            isNight: Bool = false,
            temperature: String,
            low: String? = nil
        ) {
            self.id = id
            self.label = label
            self.condition = condition
            self.isNight = isNight
            self.temperature = temperature
            self.low = low
        }
    }

    /// The steps of the forecast that fall on one day.
    public struct ForecastDay: Identifiable {
        public let id: String
        public let header: String?
        public let items: [ForecastItem]

        /// - Parameter header: The day's name over its steps, for a forecast with several steps a
        ///   day. A daily forecast names the day in each step instead.
        public init(id: String, header: String? = nil, items: [ForecastItem]) {
            self.id = id
            self.header = header
            self.items = items
        }
    }

    @Environment(\.locale) private var locale
    private let state: String
    private let condition: HAWeatherCondition?
    private let fallbackIcon: MaterialDesignIcons
    private let lastChanged: Date
    private let now: Date
    private let temperature: String?
    private let temperatureUnit: String?
    private let secondary: String?
    private let readings: [Reading]
    private let forecastTitle: String?
    private let forecastTabs: [HATabItem]
    private let forecastType: Binding<String?>
    private let forecast: [ForecastDay]?
    private let attribution: String?

    /// - Parameters:
    ///   - condition: The state as a condition the app knows, which is drawn; any other state
    ///     shows `fallbackIcon`.
    ///   - temperature: The temperature now, without its unit, which is drawn smaller beside it.
    ///   - secondary: The line under the temperature: today's high and low, or the humidity.
    ///   - forecastTitle: The forecast's heading, for an entity that has a forecast.
    ///   - forecastTabs: The kinds of forecast to choose from, when there is more than one.
    ///   - forecast: The forecast by day. `nil` while it loads.
    public init(
        state: String,
        condition: HAWeatherCondition?,
        fallbackIcon: MaterialDesignIcons = .weatherCloudyIcon,
        lastChanged: Date,
        now: Date,
        temperature: String? = nil,
        temperatureUnit: String? = nil,
        secondary: String? = nil,
        readings: [Reading] = [],
        forecastTitle: String? = nil,
        forecastTabs: [HATabItem] = [],
        forecastType: Binding<String?> = .constant(nil),
        forecast: [ForecastDay]? = nil,
        attribution: String? = nil
    ) {
        self.state = state
        self.condition = condition
        self.fallbackIcon = fallbackIcon
        self.lastChanged = lastChanged
        self.now = now
        self.temperature = temperature
        self.temperatureUnit = temperatureUnit
        self.secondary = secondary
        self.readings = readings
        self.forecastTitle = forecastTitle
        self.forecastTabs = forecastTabs
        self.forecastType = forecastType
        self.forecast = forecast
        self.attribution = attribution
    }

    private var lastChangedText: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = locale
        formatter.unitsStyle = .full
        return formatter.localizedString(for: lastChanged, relativeTo: now)
    }

    private static let iconSize: CGFloat = 64
    private static let forecastIconSize: CGFloat = 40
    /// `.flex { height: 32px }`.
    private static let readingHeight: CGFloat = 32

    public var body: some View {
        VStack(alignment: .leading, spacing: .zero) {
            HStack(spacing: DesignSystem.Spaces.two) {
                Group {
                    if let condition {
                        HAWeatherStateIcon(condition, size: Self.iconSize)
                    } else {
                        MaterialDesignIconsImage(icon: fallbackIcon, size: Self.iconSize)
                            .foregroundStyle(Color.haPrimary)
                    }
                }
                VStack(alignment: .leading, spacing: .zero) {
                    // `--ha-font-size-3xl` on a condensed line.
                    Text(state)
                        .font(.system(size: 28))
                        .lineLimit(1)
                    Text(lastChangedText)
                        .font(.system(size: 14))
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                        .lineLimit(1)
                }
                Spacer(minLength: DesignSystem.Spaces.oneAndHalf)
                VStack(alignment: .trailing, spacing: .zero) {
                    if let temperature {
                        HStack(alignment: .firstTextBaseline, spacing: DesignSystem.Spaces.one) {
                            Text(temperature)
                                .font(.system(size: 28))
                            if let temperatureUnit {
                                // `--ha-font-size-2xl`, set against the figure.
                                Text(temperatureUnit)
                                    .font(.system(size: 24))
                            }
                        }
                        .lineLimit(1)
                        .fixedSize()
                    }
                    if let secondary {
                        Text(secondary)
                            .font(.system(size: 14))
                            .foregroundStyle(Color(uiColor: .secondaryLabel))
                            .lineLimit(1)
                    }
                }
            }
            .accessibilityElement(children: .combine)
            .padding(.bottom, DesignSystem.Spaces.two)

            ForEach(readings) { reading in
                HStack(spacing: .zero) {
                    MaterialDesignIconsImage(icon: reading.icon, size: 24)
                        .foregroundStyle(Color.haPrimary)
                        .padding(.leading, DesignSystem.Spaces.one)
                    Text(reading.label)
                        .padding(.leading, DesignSystem.Spaces.three)
                    Spacer(minLength: DesignSystem.Spaces.one)
                    Text(reading.value)
                }
                .font(.system(size: 14))
                .frame(height: Self.readingHeight)
                .accessibilityElement(children: .combine)
            }

            if let forecastTitle {
                // `.section { font-size: 1.2em }`
                Text(forecastTitle)
                    .font(.system(size: 17))
                    .padding(.top, DesignSystem.Spaces.two)
                    .padding(.bottom, DesignSystem.Spaces.one)
                    .accessibilityAddTraits(.isHeader)
                if forecastTabs.count > 1 {
                    HATabGroup(tabs: forecastTabs, selection: forecastType)
                }
                if let forecast, !forecast.isEmpty {
                    // Spread over the dialog's width while it fits, scrolled sideways once it
                    // does not: `justify-content: space-around; overflow-x: auto`.
                    ViewThatFits(in: .horizontal) {
                        forecastRow(forecast, spreads: true)
                        ScrollView(.horizontal, showsIndicators: false) {
                            forecastRow(forecast, spreads: false)
                        }
                    }
                } else if forecast == nil {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .frame(height: 120)
                }
            }

            if let attribution {
                Text(attribution)
                    .font(.system(size: 14))
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.top, DesignSystem.Spaces.two)
            }
        }
        .foregroundStyle(Color(uiColor: .label))
    }
}

extension HAMoreInfoWeather {
    /// The days of the forecast side by side, each over its steps.
    private func forecastRow(_ forecast: [ForecastDay], spreads: Bool) -> some View {
        HStack(alignment: .top, spacing: .zero) {
            ForEach(forecast) { day in
                VStack(spacing: DesignSystem.Spaces.half) {
                    if let header = day.header {
                        Text(header)
                            .font(.system(size: 14, weight: .semibold))
                    }
                    HStack(alignment: .top, spacing: .zero) {
                        ForEach(day.items) { item in
                            VStack(spacing: DesignSystem.Spaces.micro) {
                                Text(item.label)
                                    .font(.system(size: 14))
                                    .foregroundStyle(Color(uiColor: day.header == nil ? .label : .secondaryLabel))
                                if let condition = item.condition {
                                    HAWeatherStateIcon(condition, isNight: item.isNight, size: Self.forecastIconSize)
                                        .padding(.vertical, DesignSystem.Spaces.half)
                                }
                                Text(item.temperature)
                                    .font(.system(size: 16))
                                Text(item.low ?? " ")
                                    .font(.system(size: 14))
                                    .foregroundStyle(Color(uiColor: .secondaryLabel))
                                    .padding(.top, DesignSystem.Spaces.micro)
                            }
                            .lineLimit(1)
                            .fixedSize()
                            .padding(.horizontal, DesignSystem.Spaces.oneAndHalf)
                            .accessibilityElement(children: .combine)
                        }
                    }
                }
                .frame(maxWidth: spreads ? .infinity : nil)
            }
        }
        .padding(.horizontal, DesignSystem.Spaces.two)
        .padding(.top, DesignSystem.Spaces.two)
    }
}

#Preview {
    ScrollView {
        HAMoreInfoWeather(
            state: "Sunny",
            condition: .sunny,
            lastChanged: Date(timeIntervalSinceNow: -3300),
            now: Date(),
            temperature: "21.6",
            temperatureUnit: "°C",
            secondary: "19 °C / 8 °C",
            readings: [
                .init(id: "pressure", icon: .gaugeIcon, label: "Air pressure", value: "1,099 hPa"),
                .init(id: "humidity", icon: .waterPercentIcon, label: "Humidity", value: "92%"),
                .init(id: "wind", icon: .weatherWindyIcon, label: "Wind speed", value: "1.8 km/h"),
            ],
            forecastTitle: "Forecast:",
            forecast: [
                .init(
                    id: "wed",
                    items: [.init(id: "wed", label: "Wed", condition: .rainy, temperature: "19°", low: "8°")]
                ),
                .init(
                    id: "thu",
                    items: [.init(id: "thu", label: "Thu", condition: .cloudy, temperature: "15°", low: "9°")]
                ),
                .init(
                    id: "fri",
                    items: [.init(id: "fri", label: "Fri", condition: .sunny, temperature: "12°", low: "6°")]
                ),
            ],
            attribution: "Powered by Home Assistant"
        )
        .padding(DesignSystem.Spaces.three)
    }
}

extension HAMoreInfoWeather: FrontendComponent {
    public static var frontendComponentName: String { "more-info-weather" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
