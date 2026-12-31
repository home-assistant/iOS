import Foundation
import HADesignSystemKit
import HAKit
import SwiftUI

extension WatchEntityScreenBuilder {
    func sensor() -> WatchEntityScreen {
        let unit = string("unit_of_measurement")
        guard let number = Double(state) else {
            // A word: a timestamp, the stage of a washer, free text.
            var fill = stateFill(active: false)
            fill.timeline = deviceClass == "enum" ? history?.periods(in: [state]) : nil
            return WatchEntityScreen(content: .fill(fill), showsDetails: true)
        }
        // The state as the frontend rounds it, without its unit.
        let value = unit.flatMap { stateText.hasSuffix(" \($0)") ? String(stateText.dropLast($0.count + 1)) : nil }
            ?? stateText
        if deviceClass == "battery", unit == "%" {
            // The frontend's battery colours: green from 70, orange from 30, red below.
            let tint = number >= 70 ? FrontendColors.greenColor.color
                : (number >= 30 ? FrontendColors.orangeColor.color : FrontendColors.redColor.color)
            let fill = WatchEntityFill(
                icon: icon,
                value: value,
                unit: unit,
                warning: warning,
                level: min(max(number / 100, 0), 1),
                color: tint,
                usesDarkText: Self.usesDarkText(on: tint)
            )
            return WatchEntityScreen(content: .fill(fill), showsDetails: true)
        }
        let isTotal = ["total", "total_increasing"].contains(string("state_class") ?? "")
        let series = (isTotal ? history?.increases() : history?.series()) ?? []
        let digits = value.contains(where: { !$0.isNumber && $0 != "-" }) ? 1 : 0
        return WatchEntityScreen(
            content: .chart(.init(
                icon: icon,
                value: isTotal && !series.isEmpty ? format(series.reduce(0, +), fractionDigits: 1) : value,
                unit: unit,
                series: series,
                isTotal: isTotal,
                low: isTotal ? nil : series.min().map { format($0, fractionDigits: digits) },
                high: isTotal ? nil : series.max().map { format($0, fractionDigits: digits) },
                span: Self.hours(24, locale: locale),
                color: .haPrimary,
                warning: warning
            )),
            showsDetails: true
        )
    }

    /// A number of hours as the system abbreviates it ("24h").
    static func hours(_ count: Double, locale: Locale) -> String {
        let formatter = MeasurementFormatter()
        formatter.locale = locale
        formatter.unitStyle = .short
        formatter.unitOptions = .providedUnit
        formatter.numberFormatter.maximumFractionDigits = 0
        return formatter.string(from: Measurement(value: count, unit: UnitDuration.hours))
    }

    func binarySensor() -> WatchEntityScreen {
        var fill = stateFill(active: isOn)
        fill.timeline = history?.periods(in: [Domain.State.on.rawValue])
        return WatchEntityScreen(content: .fill(fill), showsDetails: true)
    }

    func person() -> WatchEntityScreen {
        let home = state == "home"
        var fill = stateFill(active: home)
        if entity.domain == Domain.person.rawValue {
            fill.initials = name.first.map { String($0).uppercased() }
        }
        fill.timeline = history?.periods(in: ["home"])
        return WatchEntityScreen(content: .fill(fill), showsDetails: true)
    }

    func weather() -> WatchEntityScreen {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.timeZone = timeZone
        formatter.setLocalizedDateFormatFromTemplate("j")
        func temperatureText(_ value: Double) -> String {
            format(value, fractionDigits: 0) + "°"
        }
        return WatchEntityScreen(
            content: .weather(.init(
                icon: icon,
                temperature: double("temperature").map(temperatureText) ?? "",
                condition: stateText,
                hours: forecast.filter { $0.date > now }.prefix(4).enumerated().map { index, hour in
                    .init(
                        id: index,
                        time: formatter.string(from: hour.date),
                        icon: Self.weatherIcon(hour.condition),
                        temperature: temperatureText(hour.temperature)
                    )
                },
                color: color
            )),
            showsDetails: true
        )
    }

    /// The frontend's icon for a weather condition.
    static func weatherIcon(_ condition: String) -> MaterialDesignIcons {
        switch condition {
        case "clear-night": return .weatherNightIcon
        case "cloudy": return .weatherCloudyIcon
        case "exceptional": return .alertCircleOutlineIcon
        case "fog": return .weatherFogIcon
        case "hail": return .weatherHailIcon
        case "lightning": return .weatherLightningIcon
        case "lightning-rainy": return .weatherLightningRainyIcon
        case "pouring": return .weatherPouringIcon
        case "rainy": return .weatherRainyIcon
        case "snowy": return .weatherSnowyIcon
        case "snowy-rainy": return .weatherSnowyRainyIcon
        case "sunny": return .weatherSunnyIcon
        case "windy": return .weatherWindyIcon
        case "windy-variant": return .weatherWindyVariantIcon
        default: return .weatherPartlyCloudyIcon
        }
    }
}
