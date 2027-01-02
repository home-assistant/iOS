import Foundation
import HADesignSystemKit
import HAKit
import SFSafeSymbols
import SwiftUI
#if os(macOS)
import AppKit
#else
import UIKit
#endif

/// Decides what the watch shows for an entity: which kind of screen its domain and device class
/// get, what it says, its colour, and what each control calls.
///
/// It only reads the entity, so every decision can be tested without a watch or a server.
public struct WatchEntityScreenBuilder {
    public var entity: HAEntity
    public var serverId: String?
    public var now: Date
    public var locale: Locale
    public var timeZone: TimeZone
    /// The entity's last day, once the watch has read it.
    public var history: WatchEntityHistory?
    /// Whether the state could not be refreshed for a while.
    public var isStale: Bool
    /// Whether the screen moves its second value: a blind's tilt, a thermostat's upper temperature.
    public var isAlternate: Bool
    /// The next hours of a weather entity, once the watch has read them.
    public var forecast: [WatchEntityForecast]
    /// The server's icons by domain and device class, when the watch has them. Without them an
    /// entity that has no icon of its own gets the one the app knows for its domain.
    public var componentIcons: EntityComponentIconsMap?
    /// Whether the system has a picker for dates and times, which it has from watchOS 10. Without
    /// one they are only shown.
    public var canEditDates: Bool

    public init(
        entity: HAEntity,
        serverId: String? = nil,
        now: Date = Current.date(),
        locale: Locale = .current,
        timeZone: TimeZone = .current,
        history: WatchEntityHistory? = nil,
        isStale: Bool = false,
        isAlternate: Bool = false,
        forecast: [WatchEntityForecast] = [],
        componentIcons: EntityComponentIconsMap? = nil,
        canEditDates: Bool = true
    ) {
        self.entity = entity
        self.serverId = serverId
        self.now = now
        self.locale = locale
        self.timeZone = timeZone
        self.history = history
        self.isStale = isStale
        self.isAlternate = isAlternate
        self.forecast = forecast
        self.componentIcons = componentIcons
        self.canEditDates = canEditDates
    }

    public func screen() -> WatchEntityScreen {
        guard state != Domain.State.unavailable.rawValue else {
            return WatchEntityScreen(
                content: .fill(.init(icon: icon, value: stateText, caption: since)),
                isUnavailable: true
            )
        }
        switch Domain(rawValue: entity.domain) {
        case .light: return light()
        case .fan: return fan()
        case .cover: return cover()
        case .valve: return valve()
        case .lock: return lock()
        case .climate: return climate()
        case .waterHeater: return waterHeater()
        case .humidifier: return humidifier()
        case .vacuum: return vacuum()
        case .lawnMower: return lawnMower()
        case .mediaPlayer: return mediaPlayer()
        case .alarmControlPanel: return alarm()
        case .sensor: return sensor()
        case .binarySensor: return binarySensor()
        case .switch, .inputBoolean, .siren, .remote, .group: return toggle()
        case .automation: return automation()
        case .number, .inputNumber: return number()
        case .counter: return counter()
        case .select, .inputSelect: return select()
        case .text, .inputText: return text()
        case .date, .time, .dateTime, .inputDatetime: return dateTime()
        case .timer: return timer()
        case .button, .inputButton: return button()
        case .scene: return scene()
        case .script: return script()
        case .update: return update()
        case .person, .deviceTracker: return person()
        case .weather: return weather()
        case .camera, .image: return picture()
        case .event: return event()
        default: return other()
        }
    }

    // MARK: - Reading the entity

    var state: String { entity.state }
    var attributes: [String: Any] { entity.attributes.dictionary }
    var isOn: Bool { state == Domain.State.on.rawValue }
    var features: Int { (attributes["supported_features"] as? Int) ?? 0 }
    var deviceClass: String? { attributes["device_class"] as? String }
    var icon: MaterialDesignIcons { entity.getMDI(componentIcons: componentIcons) }

    func supports(_ feature: Int) -> Bool {
        features & feature != 0
    }

    func double(_ key: String) -> Double? {
        switch attributes[key] {
        case let value as Double: return value
        case let value as Int: return Double(value)
        case let value as String: return Double(value)
        default: return nil
        }
    }

    func string(_ key: String) -> String? {
        attributes[key] as? String
    }

    func strings(_ key: String) -> [String] {
        (attributes[key] as? [String]) ?? []
    }

    /// Whether the frontend draws the entity in its state colour now.
    var isActive: Bool {
        EntityStateActive.isActive(domain: entity.domain, state: state.lowercased())
    }

    /// The frontend's colour for the entity as it is now.
    var color: Color {
        color(forState: state)
    }

    func color(forState state: String) -> Color {
        EntityIconColorProvider.iconColor(domain: entity.domain, state: state, attributes: attributes)
    }

    /// The state as the frontend words it for the entity's domain and device class.
    var stateText: String {
        Domain(rawValue: entity.domain)?.contextualStateDescription(for: entity, serverId: serverId)
            ?? Domain.localizedState(for: state, domain: entity.domain).leadingCapitalized
    }

    func stateName(_ state: String) -> String {
        Domain.localizedState(for: state, domain: entity.domain).leadingCapitalized
    }

    /// How long the entity has been in its state, as the system words it ("2 hr. ago").
    var since: String {
        relative(entity.lastChanged)
    }

    func relative(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = locale
        formatter.unitsStyle = .abbreviated
        // A state that changed this very second reads "in 0 sec." otherwise.
        return formatter.localizedString(for: min(date, now.addingTimeInterval(-1)), relativeTo: now)
    }

    var warning: String? {
        isStale ? L10n.Watch.EntityScreen.stale : nil
    }

    func format(_ value: Double, fractionDigits: Int = 1) -> String {
        let formatter = NumberFormatter()
        formatter.locale = locale
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = fractionDigits
        return formatter.string(from: value as NSNumber) ?? "\(value)"
    }

    /// A temperature with as many decimals as its step needs, and always one when it has any, so
    /// the number doesn't change width as it is stepped through.
    func temperature(_ value: Double, step: Double = 0.5) -> String {
        let formatter = NumberFormatter()
        formatter.locale = locale
        formatter.numberStyle = .decimal
        let digits = step.truncatingRemainder(dividingBy: 1) == 0 ? 0 : 1
        formatter.minimumFractionDigits = digits
        formatter.maximumFractionDigits = digits
        return formatter.string(from: value as NSNumber) ?? "\(value)"
    }

    // MARK: - Colour

    /// Whether text over a colour is dark. Light colours and the warm ones (red to green) take dark
    /// text; the deep blues, purples and teals read better in white.
    public static func usesDarkText(on color: Color) -> Bool {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        var hue: CGFloat = 0, saturation: CGFloat = 0, brightness: CGFloat = 0
        #if os(macOS)
        // AppKit raises when asked for the components of a color that is not in an RGB space.
        let resolved = NSColor(color).usingColorSpace(.extendedSRGB) ?? .black
        #else
        let resolved = UIColor(color)
        #endif
        if let components = resolved.rgbaComponents {
            (red, green, blue, alpha) = components
        }
        resolved.getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha)
        func linear(_ channel: CGFloat) -> CGFloat {
            channel <= 0.03928 ? channel / 12.92 : pow((channel + 0.055) / 1.055, 2.4)
        }
        let luminance = 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)
        if luminance >= 0.3 {
            return true
        }
        let isWarm = hue * 360 <= 170 && saturation > 0.2
        return isWarm && luminance >= 0.15
    }

    // MARK: - Pieces every domain uses

    /// A screen that is entirely the entity's colour while it is active, and black while it is not.
    func stateFill(
        value: String? = nil,
        label: String? = nil,
        caption: String? = nil,
        active: Bool? = nil,
        color: Color? = nil
    ) -> WatchEntityFill {
        let color = color ?? self.color
        return WatchEntityFill(
            icon: icon,
            label: label,
            value: value ?? stateText,
            caption: caption ?? since,
            warning: warning,
            level: (active ?? isActive) ? 1 : 0,
            color: color,
            usesDarkText: Self.usesDarkText(on: color)
        )
    }

    func command(
        _ service: Service,
        domain: String? = nil,
        data: [String: AnyHashable] = [:],
        expectedState: String? = nil,
        expectedAttributes: [String: AnyHashable] = [:]
    ) -> WatchEntityCommand {
        WatchEntityCommand(
            domain: domain ?? entity.domain,
            service: service.rawValue,
            data: data,
            expectedState: expectedState,
            expectedAttributes: expectedAttributes
        )
    }

    func call(
        _ service: Service,
        data: [String: AnyHashable] = [:],
        expectedState: String? = nil,
        expectedAttributes: [String: AnyHashable] = [:]
    ) -> WatchEntityAction {
        .call(command(service, data: data, expectedState: expectedState, expectedAttributes: expectedAttributes))
    }

    /// Turns the entity on or off, showing the other state at once.
    var toggleAction: WatchEntityAction {
        call(.toggle, expectedState: isOn ? Domain.State.off.rawValue : Domain.State.on.rawValue)
    }

    func button(
        _ symbol: SFSymbol,
        _ title: String,
        isOn: Bool = false,
        isEnabled: Bool = true,
        _ action: WatchEntityAction
    ) -> WatchEntityButton {
        WatchEntityButton(symbol: .system(symbol), title: title, isOn: isOn, isEnabled: isEnabled, action: action)
    }

    /// A list where each option calls the same action with itself as the value.
    func optionsMenu(
        title: String,
        options: [String],
        selected: String?,
        service: Service,
        key: String,
        name: (String) -> String = { ClimateControlState.displayName(forMode: $0) }
    ) -> WatchEntityMenu {
        WatchEntityMenu(title: title, items: options.map { option in
            .init(
                id: option,
                title: name(option),
                isSelected: option == selected,
                action: call(service, data: [key: option], expectedAttributes: [key: option])
            )
        })
    }

    /// The row of a setting in the list behind "…", which opens the setting's own options.
    func settingItem(_ menu: WatchEntityMenu, icon: MaterialDesignIcons? = nil) -> WatchEntityMenu.Item {
        .init(
            id: menu.title,
            title: menu.title,
            value: menu.items.first(where: \.isSelected)?.title,
            icon: icon,
            action: .menu(menu)
        )
    }

    /// The button at the top right that opens what doesn't fit in the corners. Nil with nothing to show.
    func moreButton(_ items: [WatchEntityMenu.Item?]) -> WatchEntityButton? {
        let items = items.compactMap { $0 }
        guard !items.isEmpty else { return nil }
        return button(.ellipsis, L10n.Component.moreInformation, .menu(.init(title: name, items: items)))
    }

    /// What the entity is called: the name the server gives it, or its ID when it has none.
    public var name: String {
        entity.attributes.friendlyName ?? entity.entityId
    }

    // MARK: - Domains without a screen of their own

    /// The state, large, in the domain's colour when the frontend gives it one.
    func other() -> WatchEntityScreen {
        let colored = isActive && EntityStateColor.stateColoredDomains.contains(entity.domain)
        return WatchEntityScreen(content: .fill(stateFill(active: colored)))
    }

    /// An event's state is when it last happened; what happened is its type.
    func event() -> WatchEntityScreen {
        let type = string("event_type").map { ClimateControlState.displayName(forMode: $0) }
        let last = Self.date(from: state).map(relative)
        return WatchEntityScreen(
            content: .fill(stateFill(value: type, caption: last, active: false))
        )
    }

    func toggle() -> WatchEntityScreen {
        var command = command(.toggle, expectedState: isOn ? Domain.State.off.rawValue : Domain.State.on.rawValue)
        if entity.domain == Domain.group.rawValue {
            // A group has no actions of its own: the server toggles its members.
            command.domain = "homeassistant"
        }
        return WatchEntityScreen(content: .fill(stateFill()), tap: .call(command))
    }

    func automation() -> WatchEntityScreen {
        WatchEntityScreen(
            content: .fill(stateFill(caption: lastTriggered)),
            trailing: button(.playFill, FrontendStrings.uiCardAutomationTrigger, call(.trigger)),
            tap: toggleAction
        )
    }

    private var lastTriggered: String? {
        string("last_triggered").flatMap(Self.date(from:)).map(relative)
    }

    static func date(from text: String) -> Date? {
        let fractional = ISO8601DateFormatter()
        fractional.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return fractional.date(from: text) ?? ISO8601DateFormatter().date(from: text)
    }
}
