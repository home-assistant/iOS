import Foundation
import HADashboardRuntimeKit
import HADesignSystemKit

/// How the values a form sends the server are read into the design system's fields and written
/// back, as the frontend's selectors write them: a time as `HH:MM:SS`, a date as `YYYY-MM-DD`, a
/// moment as `YYYY-MM-DD HH:MM:SS`, a duration as its parts.
enum DashboardSelectorValues {
    /// `HH:MM:SS` or `HH:MM`, as a time selector's value.
    static func time(_ value: HADashboardValue?) -> HATimeComponents {
        let parts = (value?.stringValue ?? "").split(separator: ":").map { Int($0) ?? 0 }
        return HATimeComponents(
            hours: parts.first ?? 0,
            minutes: parts.dropFirst().first ?? 0,
            seconds: parts.dropFirst(2).first ?? 0
        )
    }

    static func timeValue(_ time: HATimeComponents) -> HADashboardValue {
        .string(String(format: "%02d:%02d:%02d", time.hours, time.minutes, time.seconds))
    }

    /// The calendar a form's dates are written in: Gregorian, in UTC, so a date stays the day it
    /// was picked on whatever the device's time zone.
    static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .current
        return calendar
    }()

    private static func formatter(_ format: String) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = format
        return formatter
    }

    private static let dateFormatter = formatter("yyyy-MM-dd")
    private static let dateTimeFormatter = formatter("yyyy-MM-dd HH:mm:ss")

    static func date(_ value: HADashboardValue?) -> Date? {
        value?.stringValue.flatMap { dateFormatter.date(from: String($0.prefix(10))) }
    }

    static func dateValue(_ date: Date?) -> HADashboardValue? {
        date.map { .string(dateFormatter.string(from: $0)) }
    }

    static func dateTime(_ value: HADashboardValue?) -> Date? {
        guard let text = value?.stringValue else {
            return nil
        }
        return dateTimeFormatter.date(from: text.replacingOccurrences(of: "T", with: " ").prefix(19).description)
    }

    static func dateTimeValue(_ date: Date?) -> HADashboardValue? {
        date.map { .string(dateTimeFormatter.string(from: $0)) }
    }

    /// A duration as `{days, hours, minutes, seconds, milliseconds}`, or as the seconds a number
    /// is, negative ones taken apart from their sign.
    static func duration(_ value: HADashboardValue?) -> (components: HATimeComponents, isNegative: Bool) {
        if let seconds = value?.doubleValue {
            let total = Int(abs(seconds))
            return (
                HATimeComponents(hours: total / 3600, minutes: total / 60 % 60, seconds: total % 60),
                seconds < 0
            )
        }
        let parts = ["days", "hours", "minutes", "seconds", "milliseconds"].map { value?[$0]?.intValue ?? 0 }
        return (
            HATimeComponents(
                days: abs(parts[0]),
                hours: abs(parts[1]),
                minutes: abs(parts[2]),
                seconds: abs(parts[3]),
                milliseconds: abs(parts[4])
            ),
            parts.contains { $0 < 0 }
        )
    }

    /// The parts a duration is sent with: those its field shows, negated when it is negative.
    static func durationValue(
        _ components: HATimeComponents,
        isNegative: Bool,
        selector: HADashboardDurationSelector
    ) -> HADashboardValue {
        let sign = isNegative ? -1 : 1
        var value: [String: HADashboardValue] = [
            "hours": .number(Double(sign * components.hours)),
            "minutes": .number(Double(sign * components.minutes)),
            "seconds": .number(Double(sign * components.seconds)),
        ]
        if selector.enableDay {
            value["days"] = .number(Double(sign * components.days))
        }
        if selector.enableMillisecond {
            value["milliseconds"] = .number(Double(sign * components.milliseconds))
        }
        return .object(value)
    }

    /// A value that may be one or a list, as a list.
    static func list(_ value: HADashboardValue?) -> [String] {
        value?.stringArrayValue ?? []
    }

    /// A target as `{entity_id, device_id, area_id, floor_id, label_id}`, each one or a list.
    static func target(_ value: HADashboardValue?) -> [HATargetKind: [String]] {
        var target: [HATargetKind: [String]] = [:]
        for kind in HATargetKind.allCases {
            let ids = list(value?[kind.targetKey])
            if !ids.isEmpty {
                target[kind] = ids
            }
        }
        return target
    }

    static func targetValue(_ target: [HATargetKind: [String]]) -> HADashboardValue {
        .object(Dictionary(uniqueKeysWithValues: target.map { kind, ids in
            (kind.targetKey, HADashboardValue.array(ids.map(HADashboardValue.string)))
        }))
    }

    /// A value as JSON text, for the fields only the frontend's editors draw.
    static func json(_ value: HADashboardValue?) -> String {
        // In a list for the check, which only takes lists and objects.
        guard let value, JSONSerialization.isValidJSONObject([value.anyValue]),
              let data = try? JSONSerialization.data(
                  withJSONObject: value.anyValue,
                  options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes, .fragmentsAllowed]
              ) else {
            return ""
        }
        return String(decoding: data, as: UTF8.self)
    }

    /// JSON text as a value; `nil` when it does not read as JSON.
    static func jsonValue(_ text: String) -> HADashboardValue? {
        guard let data = text.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed]) else {
            return nil
        }
        return HADashboardValue(any: object)
    }
}
