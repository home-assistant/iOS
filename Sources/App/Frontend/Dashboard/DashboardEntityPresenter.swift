import HAKit
import Shared
import SwiftUI

/// Turns an entity into what a card shows of it: an icon, a color, a name and a line about its
/// state.
///
/// It leans on what the rest of the app already draws entities with (the widgets, CarPlay, the
/// watch), so a tile on a native dashboard reads the same as the same entity anywhere else.
struct DashboardEntityPresenter {
    let hass: HomeAssistantSnapshot
    /// The server's `entity_component` icons, when they have been fetched.
    let iconsMap: EntityComponentIconsMap?
    /// The icons each integration gives its own entities, by platform, domain and translation
    /// key: the `resources` of the server's `frontend/get_icons` for the `entity` category.
    var platformIcons: HADashboardValue?
    /// Lets numeric states be shown with the precision the entity registry holds.
    let serverId: String?
    /// The server's temperature unit, for the attributes that carry none of their own.
    let temperatureUnit: String

    /// The frontend's separator between the pieces of a line: "Heat · 21 °C".
    static let separator = " · "

    // MARK: - Icon and color

    /// - Parameter override: an icon the card's configuration asks for, which wins.
    func icon(entityId: String, entity: HAEntity?, override: String? = nil) -> MaterialDesignIcons {
        if let override, !override.isEmpty {
            return MaterialDesignIcons(serversideValueNamed: override, fallback: .helpCircleOutlineIcon)
        }
        if let entity {
            // As in the frontend: an icon set on the entity itself, then the one its integration
            // gives it, then the one its domain has for the state it is in.
            if entity.attributes.icon == nil, let icon = platformIcon(entityId: entityId, state: entity.state) {
                return MaterialDesignIcons(
                    serversideValueNamed: icon,
                    fallback: entity.getMDI(componentIcons: iconsMap)
                )
            }
            return entity.getMDI(componentIcons: iconsMap)
        }
        if let icon = hass.entities[entityId]?.icon, !icon.isEmpty {
            return MaterialDesignIcons(serversideValueNamed: icon, fallback: .helpCircleOutlineIcon)
        }
        return Domain(rawValue: DashboardEntityState.domain(of: entityId))?.icon() ?? .helpCircleOutlineIcon
    }

    /// The colour the frontend's theme gives one state of one domain, when it has one. It shows
    /// whether or not the state counts as active: a locked lock is at rest, and green.
    func stateColor(_ entity: HAEntity?) -> Color? {
        guard let entity, !["unavailable", "unknown"].contains(entity.state) else {
            return nil
        }
        return FrontendColors(rawValue: "--state-\(entity.domain)-\(entity.state)-color")?.color
    }

    private func platformIcon(entityId: String, state: String) -> String? {
        guard let entry = hass.entities[entityId], let platform = entry.platform, let key = entry.translationKey else {
            return nil
        }
        let icons = platformIcons?[platform]?[DashboardEntityState.domain(of: entityId)]?[key]
        return icons?["state"]?[state]?.stringValue ?? icons?["default"]?.stringValue
    }

    func isActive(_ entity: HAEntity?) -> Bool {
        guard let entity else {
            return false
        }
        return EntityStateActive.isActive(domain: entity.domain, state: entity.state.lowercased())
    }

    /// - Parameter override: a color the card's configuration names. As in the frontend's tile, it
    ///   only shows while the entity is active.
    func color(entity: HAEntity?, override: String? = nil) -> Color {
        guard let entity else {
            return .haDisabled
        }
        if isActive(entity), let color = DashboardColor.color(named: override) {
            return color
        }
        // A colour the frontend's theme has for this very state of this domain (a locked lock is
        // green, an armed alarm is its mode's colour) comes before what the domain has for being
        // active or not.
        if let color = stateColor(entity) {
            return color
        }
        // Then the colour the theme has for the domain being active (an open cover is purple). A
        // light is left to what follows, which knows the colour the light itself is.
        if entity.domain != "light", isActive(entity),
           let color = FrontendColors(rawValue: "--state-\(entity.domain)-active-color")?.color {
            return color
        }
        return EntityIconColorProvider.iconColor(
            domain: entity.domain,
            state: entity.state,
            attributes: entity.attributes.dictionary
        )
    }

    // MARK: - Text

    /// The entity's full name, its device's in front of its own: what the frontend shows when a
    /// card does not say otherwise.
    ///
    /// It is put together from the registries, as the frontend does. The state's `friendly_name`
    /// is only the fallback for an entity the registry does not know.
    func name(entityId: String, entity: HAEntity?) -> String {
        let context = hass.context(of: entityId)
        if let entry = context.entry {
            if entry.hasEntityName {
                let parts = [context.device?.displayName, entry.name].compactMap { $0 }.filter { !$0.isEmpty }
                if !parts.isEmpty {
                    return parts.joined(separator: " ")
                }
            } else if let name = entry.name, !name.isEmpty {
                return name
            }
        }
        if let name = entity?.attributes.dictionary["friendly_name"] as? String, !name.isEmpty {
            return name
        }
        return entityId
    }

    /// A line of text as a card configures it, or as `defaultParts` say when it does not.
    ///
    /// - Returns: `nil` when the line is hidden or has nothing to say.
    func text(
        _ content: HADashboardEntityContent?,
        defaultParts: [HADashboardEntityContentPart],
        entityId: String,
        entity: HAEntity?
    ) -> String? {
        let parts: [HADashboardEntityContentPart]
        switch content {
        case .hidden:
            return nil
        case let .text(text):
            return text
        case let .parts(configured):
            parts = configured
        case nil:
            parts = defaultParts
        }

        var values = parts.map { value(of: $0, entityId: entityId, entity: entity) }
        // Attributes an entity does not have right now (a light that is off has no brightness)
        // leave a line that says nothing, so the state takes the place of the first of them.
        let attributeIndices = parts.indices.filter { index in
            if case .attribute = parts[index] {
                return true
            }
            return false
        }
        let showsState = parts.contains { part in
            if case .state(variant: nil) = part {
                return true
            }
            return false
        }
        if let first = attributeIndices.first, !showsState, attributeIndices.allSatisfy({ values[$0] == nil }) {
            values[first] = value(of: .state(variant: nil), entityId: entityId, entity: entity)
        }
        // A device and the entity that is its main feature have one name between them, which is
        // said once.
        let pieces = values.compactMap { $0 }.filter { !$0.isEmpty }.reduce(into: [String]()) { pieces, piece in
            if pieces.last != piece {
                pieces.append(piece)
            }
        }
        let line = pieces.joined(separator: Self.separator)
        return line.isEmpty ? nil : line
    }

    /// What a tile says under an entity's name when its configuration leaves it alone: the
    /// frontend's `DEFAULT_STATE_CONTENT_DOMAINS`.
    static func defaultStateParts(forDomain domain: String) -> [HADashboardEntityContentPart] {
        switch domain {
        case "cover", "valve":
            return [.state(variant: nil), .attribute("current_position")]
        case "fan":
            return [.attribute("percentage")]
        case "humidifier":
            return [.state(variant: nil), .attribute("current_humidity")]
        case "light":
            return [.attribute("brightness")]
        case "climate":
            return [.state(variant: nil), .attribute("current_temperature")]
        default:
            return [.state(variant: nil)]
        }
    }

    /// The entity's state the way the rest of the app writes it: localized, with its unit, and
    /// with what its domain adds ("Heat · 21.5°").
    func stateText(_ entity: HAEntity) -> String {
        if let domain = Domain(rawValue: entity.domain) {
            return domain.contextualStateDescription(for: entity, serverId: serverId)
        }
        let state = entity.localizedState.leadingCapitalized
        if let unit = entity.attributes.dictionary["unit_of_measurement"] as? String, !unit.isEmpty {
            return "\(state) \(unit)"
        }
        return state
    }

    private func value(of part: HADashboardEntityContentPart, entityId: String, entity: HAEntity?) -> String? {
        switch part {
        case let .name(type):
            return name(type, entityId: entityId, entity: entity)
        case let .state(variant):
            guard let entity else {
                return L10n.NativeHome.entityNotFound
            }
            switch variant {
            case "last_changed":
                return Self.relativeTime(entity.lastChanged)
            case "last_updated":
                return Self.relativeTime(entity.lastUpdated)
            default:
                // A thermostat's state is its mode alone here. The app's own description of one
                // adds the temperature, which a card says with an attribute of its own.
                if entity.domain == "climate", !["unavailable", "unknown"].contains(entity.state) {
                    return ClimateHvacMode.localizedTitle(forMode: entity.state)
                }
                return stateText(entity)
            }
        case let .attribute(attribute):
            return entity.flatMap { attributeText(attribute, of: $0) }
        case let .text(text):
            return text
        case .entityId:
            return entityId
        case .unknown:
            return nil
        }
    }

    private func name(_ type: HADashboardEntityNameType, entityId: String, entity: HAEntity?) -> String? {
        let context = hass.context(of: entityId)
        switch type {
        case .entity:
            guard let entry = context.entry else {
                return name(entityId: entityId, entity: entity)
            }
            if entry.hasEntityName {
                // An entity that is its device's main feature has no name of its own; the
                // device's is then the only one there is.
                return entry.name ?? context.device?.displayName ?? name(entityId: entityId, entity: entity)
            }
            // An older integration writes the device's name into the entity's. Under a heading
            // that already says it, it is dropped.
            let fullName = name(entityId: entityId, entity: entity)
            if let deviceName = context.device?.displayName, fullName.hasPrefix(deviceName + " ") {
                return String(fullName.dropFirst(deviceName.count + 1)).leadingCapitalized
            }
            return fullName
        case .device:
            return context.device?.displayName
        case .area:
            return context.area?.name
        case .floor:
            return context.floor?.name
        case .unknown:
            return nil
        }
    }

    // MARK: - Attributes

    private static let percentageAttributes: Set<String> = [
        "current_position", "current_tilt_position", "percentage", "current_humidity", "humidity", "battery_level",
    ]

    private static let temperatureAttributes: Set<String> = [
        "current_temperature", "temperature", "target_temp_low", "target_temp_high", "apparent_temperature",
    ]

    /// An attribute's value as text, with the unit its meaning implies. `nil` when the entity does
    /// not carry the attribute, or carries it without it meaning anything right now.
    private func attributeText(_ attribute: String, of entity: HAEntity) -> String? {
        guard let value = entity.attributes.dictionary[attribute], !(value is NSNull) else {
            return nil
        }
        let number = (value as? NSNumber)?.doubleValue
        if attribute == "brightness" {
            // Brightness is 0 to 255 and only means something while the light is on.
            guard entity.state == "on", let number else {
                return nil
            }
            return "\(Int((number / 255 * 100).rounded()))%"
        }
        if Self.percentageAttributes.contains(attribute), let number {
            if attribute == "percentage", entity.state != "on" {
                return nil
            }
            return "\(Self.format(number))%"
        }
        if Self.temperatureAttributes.contains(attribute), let number {
            let unit = entity.attributes.dictionary["temperature_unit"] as? String ?? temperatureUnit
            return "\(Self.format(number)) \(unit)"
        }
        if let number {
            return Self.format(number)
        }
        if let values = value as? [Any] {
            return values.map { String(describing: $0) }.joined(separator: ", ")
        }
        return String(describing: value)
    }

    /// At most one decimal, as the frontend's dashboards round their readings.
    static func format(_ number: Double) -> String {
        number.formatted(.number.precision(.fractionLength(0 ... 1)))
    }

    private static func relativeTime(_ date: Date) -> String {
        date.formatted(.relative(presentation: .numeric, unitsStyle: .wide)).leadingCapitalized
    }
}
