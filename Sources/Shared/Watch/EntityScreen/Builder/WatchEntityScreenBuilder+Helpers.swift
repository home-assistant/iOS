import Foundation
import HADesignSystemKit
import HAKit
import SwiftUI

extension WatchEntityScreenBuilder {
    func number() -> WatchEntityScreen {
        guard let value = Double(state) else {
            return WatchEntityScreen(content: .fill(stateFill(active: false)), showsDetails: true)
        }
        let low = double("min") ?? 0
        let high = max(double("max") ?? 100, low + 1)
        let level = WatchEntityLevel(kind: .number, value: value, range: low ... high, step: double("step") ?? 1)
        let tint = Color.haPrimary
        let fill = WatchEntityFill(
            icon: icon,
            value: format(value, fractionDigits: 2),
            unit: string("unit_of_measurement"),
            warning: warning,
            level: min(max((value - low) / (high - low), 0), 1),
            color: tint,
            usesDarkText: Self.usesDarkText(on: tint)
        )
        return WatchEntityScreen(
            content: .fill(fill),
            leading: stepButton(.minus, L10n.Climate.Control.decrease, level, by: -1),
            trailing: stepButton(.plus, L10n.Climate.Control.increase, level, by: 1),
            level: level
        )
    }

    func counter() -> WatchEntityScreen {
        WatchEntityScreen(
            content: .fill(stateFill(active: false)),
            leading: button(.minus, FrontendStrings.uiCardCounterActionsDecrement, call(.decrement)),
            center: button(.arrowCounterclockwise, FrontendStrings.uiCardCounterActionsReset, call(.reset)),
            trailing: button(.plus, FrontendStrings.uiCardCounterActionsIncrement, call(.increment))
        )
    }

    func select() -> WatchEntityScreen {
        WatchEntityScreen(content: .menu(optionsMenu(
            title: name,
            options: strings("options"),
            selected: state,
            service: .selectOption,
            key: "option",
            name: { $0 }
        )))
    }

    func text() -> WatchEntityScreen {
        WatchEntityScreen(
            content: .fill(stateFill(active: false)),
            trailing: button(
                .pencil,
                L10n.editLabel,
                .text(current: state, key: "value", isSecret: false, command(.setValue))
            )
        )
    }

    func dateTime() -> WatchEntityScreen {
        // The helper says which parts it has; the date, time and datetime entities are their name.
        let domain = Domain(rawValue: entity.domain)
        let hasDate = domain == .inputDatetime ? (attributes["has_date"] as? Bool) ?? false : domain != .time
        let hasTime = domain == .inputDatetime ? (attributes["has_time"] as? Bool) ?? false : domain != .date
        guard let date = Self.date(fromState: state, timeZone: timeZone) else {
            return WatchEntityScreen(content: .fill(stateFill(active: false)), showsDetails: true)
        }
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.timeZone = timeZone
        formatter.dateStyle = .none
        formatter.timeStyle = hasTime ? .short : .none
        var fill = stateFill(active: false)
        if hasDate {
            let day = DateFormatter()
            day.locale = locale
            day.timeZone = timeZone
            day.setLocalizedDateFormatFromTemplate("dMMM")
            fill.value = hasTime ? formatter.string(from: date) : day.string(from: date)
            fill.caption = hasTime ? day.string(from: date) : since
        } else {
            fill.value = formatter.string(from: date)
        }
        return WatchEntityScreen(
            content: .fill(fill),
            trailing: canEditDates ? button(.pencil, L10n.editLabel, .editDate(.init(
                date: date, hasDate: hasDate, hasTime: hasTime, domain: entity.domain
            ))) : nil
        )
    }

    /// Reads the forms the date and time domains keep their state in: a day, a time of day, both
    /// separated by a space, or an ISO 8601 moment.
    static func date(fromState state: String, timeZone: TimeZone) -> Date? {
        if let moment = date(from: state) {
            return moment
        }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = timeZone
        for format in ["yyyy-MM-dd HH:mm:ss", "yyyy-MM-dd", "HH:mm:ss"] {
            formatter.dateFormat = format
            if let date = formatter.date(from: state) {
                return date
            }
        }
        return nil
    }

    func timer() -> WatchEntityScreen {
        let total = string("duration").flatMap(Self.seconds(from:)) ?? 0
        let remaining: Double
        switch state {
        case "active":
            remaining = string("finishes_at").flatMap(Self.date(from:)).map { max($0.timeIntervalSince(now), 0) } ?? 0
        case "paused":
            remaining = string("remaining").flatMap(Self.seconds(from:)) ?? 0
        default:
            remaining = total
        }
        let tint = color(forState: "active")
        let fill = WatchEntityFill(
            icon: icon,
            value: Self.clock(remaining),
            caption: stateText,
            warning: warning,
            // The colour runs out with the time.
            level: state == "idle" || total <= 0 ? 0 : min(max(remaining / total, 0), 1),
            color: tint,
            usesDarkText: Self.usesDarkText(on: tint)
        )
        let start = button(.playFill, L10n.Component.Timer.start, call(.start, expectedState: "active"))
        let cancel = button(.xmark, L10n.Component.Timer.cancel, call(.cancel, expectedState: "idle"))
        switch state {
        case "active":
            return WatchEntityScreen(
                content: .fill(fill),
                leading: cancel,
                center: button(.pauseFill, L10n.Component.Timer.pause, call(.pause, expectedState: "paused")),
                trailing: button(.checkmark, L10n.Component.Timer.finish, call(.finish, expectedState: "idle"))
            )
        case "paused":
            return WatchEntityScreen(content: .fill(fill), leading: cancel, center: start)
        default:
            return WatchEntityScreen(content: .fill(fill), center: start)
        }
    }

    /// Seconds as a clock shows them: "52:34", or "1:05:00" from an hour on.
    static func clock(_ seconds: Double) -> String {
        let total = Int(seconds.rounded())
        let (hours, minutes, rest) = (total / 3600, total % 3600 / 60, total % 60)
        return hours > 0
            ? String(format: "%d:%02d:%02d", hours, minutes, rest)
            : String(format: "%d:%02d", minutes, rest)
    }

    /// Seconds in a duration the server writes as "0:30:00".
    static func seconds(from text: String) -> Double? {
        let parts = text.split(separator: ":").map { Double($0) }
        guard parts.count == 3, let hours = parts[0], let minutes = parts[1], let seconds = parts[2] else { return nil }
        return hours * 3600 + minutes * 60 + seconds
    }

    func update() -> WatchEntityScreen {
        let installed = string("installed_version")
        let latest = string("latest_version")
        let tint = color(forState: Domain.State.on.rawValue)
        if (attributes["in_progress"] as? Bool) == true {
            let percentage = double("update_percentage")
            let fill = WatchEntityFill(
                icon: icon,
                label: FrontendStrings.uiCardUpdateInstalling,
                value: percentage.map { format($0, fractionDigits: 0) } ?? (latest ?? stateText),
                unit: percentage == nil ? nil : "%",
                warning: warning,
                level: percentage.map { $0 / 100 } ?? 1,
                color: tint,
                usesDarkText: Self.usesDarkText(on: tint)
            )
            return WatchEntityScreen(content: .fill(fill))
        }
        guard isOn, let latest else {
            return WatchEntityScreen(
                content: .fill(stateFill(value: installed, active: false)),
                showsDetails: true
            )
        }
        var fill = stateFill(value: latest, caption: installed, active: true)
        fill.footer = WatchEntityButton(
            symbol: .icon(icon),
            title: L10n.Component.Update.install,
            action: call(.install, expectedAttributes: ["in_progress": true])
        )
        return WatchEntityScreen(
            content: .fill(fill),
            top: moreButton([.init(
                id: "skip",
                title: L10n.Component.Update.skip,
                action: call(.skip, expectedState: Domain.State.off.rawValue)
            )])
        )
    }
}
