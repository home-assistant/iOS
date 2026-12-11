#if os(iOS)
import Foundation
import PromiseKit

/// The device's time zone and its language and region settings.
final class RegionSensor: SensorProvider {
    let request: SensorProviderRequest
    init(request: SensorProviderRequest) {
        self.request = request
    }

    func sensors() -> Promise<[WebhookSensor]> {
        let _: RegionSensorUpdateSignaler = request.dependencies.updateSignaler(for: self)
        let status = Current.systemStatus
        return .value([
            Self.timeZoneSensor(timeZone: status.timeZone(), now: Current.date()),
            Self.localeSensor(locale: status.locale()),
        ])
    }

    static func timeZoneSensor(timeZone: TimeZone, now: Date) -> WebhookSensor {
        with(WebhookSensor(
            name: "Time Zone",
            uniqueID: WebhookSensorId.timeZone.rawValue,
            icon: "mdi:map-clock",
            state: timeZone.identifier
        )) {
            var attributes: [String: Any] = [
                "UTC Offset": utcOffset(seconds: timeZone.secondsFromGMT(for: now)),
                "Daylight Saving Time": timeZone.isDaylightSavingTime(for: now),
            ]
            if let abbreviation = timeZone.abbreviation(for: now) {
                attributes["Abbreviation"] = abbreviation
            }
            $0.Attributes = attributes
        }
    }

    static func localeSensor(locale: Locale) -> WebhookSensor {
        with(WebhookSensor(
            name: "Locale",
            uniqueID: WebhookSensorId.locale.rawValue,
            icon: "mdi:translate",
            state: locale.identifier
        )) {
            var attributes = [String: Any]()
            if let language = locale.language.languageCode?.identifier {
                attributes["Language"] = language
            }
            if let region = locale.region?.identifier {
                attributes["Region"] = region
            }
            attributes["Uses Metric System"] = locale.measurementSystem != .us
            $0.Attributes = attributes
        }
    }

    /// `+01:00` style, which is how Home Assistant shows offsets.
    static func utcOffset(seconds: Int) -> String {
        let sign = seconds < 0 ? "-" : "+"
        let minutes = abs(seconds) / 60
        return String(format: "%@%02d:%02d", sign, minutes / 60, minutes % 60)
    }
}
#endif
