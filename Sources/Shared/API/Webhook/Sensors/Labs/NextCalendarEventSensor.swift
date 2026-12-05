#if os(iOS)
import Foundation
import PromiseKit

/// The next timed event in the device's calendars over the coming week, or the one under way.
final class NextCalendarEventSensor: SensorProvider {
    static let name = "Next Calendar Event"
    /// How far ahead to look. A week keeps the query cheap and still covers a weekend.
    static let lookahead: TimeInterval = 7 * 24 * 60 * 60

    private static let dateFormatter = with(ISO8601DateFormatter()) {
        $0.formatOptions = [.withInternetDateTime]
    }

    let request: SensorProviderRequest
    init(request: SensorProviderRequest) {
        self.request = request
    }

    func sensors() -> Promise<[WebhookSensor]> {
        let status = Current.systemStatus
        // Reading the calendars is the expensive part, and access stays granted after the sensor is
        // switched off, so nothing is read unless a server wants it.
        guard Current.sensors.isEnabledForAnyServer(uniqueID: WebhookSensorId.nextCalendarEvent.rawValue),
              status.isCalendarAuthorized() else {
            return .value([WebhookSensor(
                awaitingPermissionNamed: Self.name,
                uniqueID: WebhookSensorId.nextCalendarEvent.rawValue,
                deviceClass: .timestamp
            )])
        }

        let _: NextCalendarEventSensorUpdateSignaler = request.dependencies.updateSignaler(for: self)
        let now = Current.date()

        // Querying events reads the calendar database, which is not something to do on the main thread.
        return DispatchQueue.global(qos: .utility).async(.promise) {
            let event = status.nextCalendarEvent(now, now.addingTimeInterval(Self.lookahead))
            return [Self.sensor(for: event, now: now)]
        }
    }

    static func sensor(for event: CalendarEventSummary?, now: Date) -> WebhookSensor {
        with(WebhookSensor(
            name: name,
            uniqueID: WebhookSensorId.nextCalendarEvent.rawValue,
            icon: "mdi:calendar-clock",
            deviceClass: .timestamp,
            // A timestamp sensor reads "unknown" without a time, rather than showing a placeholder.
            state: event.map { dateFormatter.string(from: $0.start) } ?? "unknown"
        )) {
            guard let event else {
                $0.Attributes = [:]
                return
            }
            var attributes: [String: Any] = [
                "Title": event.title,
                "End": dateFormatter.string(from: event.end),
                "In Progress": event.start <= now,
            ]
            attributes["Location"] = event.location
            attributes["Calendar"] = event.calendarName
            $0.Attributes = attributes
        }
    }
}
#endif
