import Foundation
import HADashboardKit

/// A description of which entities a strategy wants: the frontend's `EntityFilter`.
///
/// Every criterion that is set has to match. `area`, `floor` and `device` hold optional ids, where
/// `nil` asks for an entity that has none.
public struct EntityFilter: Equatable, Sendable {
    public var domain: Set<String>?
    /// `none` asks for an entity without a device class.
    public var deviceClass: Set<String>?
    public var device: Set<String?>?
    public var area: Set<String?>?
    public var floor: Set<String?>?
    public var label: Set<String>?
    /// `none`, `config` or `diagnostic`.
    public var entityCategory: Set<String>?
    /// Leaves out entities these integrations provide.
    public var hiddenPlatform: Set<String>?
    public var hiddenDomains: Set<String>?

    public init(
        domain: Set<String>? = nil,
        deviceClass: Set<String>? = nil,
        device: Set<String?>? = nil,
        area: Set<String?>? = nil,
        floor: Set<String?>? = nil,
        label: Set<String>? = nil,
        entityCategory: Set<String>? = nil,
        hiddenPlatform: Set<String>? = nil,
        hiddenDomains: Set<String>? = nil
    ) {
        self.domain = domain
        self.deviceClass = deviceClass
        self.device = device
        self.area = area
        self.floor = floor
        self.label = label
        self.entityCategory = entityCategory
        self.hiddenPlatform = hiddenPlatform
        self.hiddenDomains = hiddenDomains
    }

    /// Whether the entity matches: the function the frontend's `generateEntityFilter` returns.
    // swiftlint:disable:next cyclomatic_complexity
    public func matches(_ entityId: String, in hass: HomeAssistantSnapshot) -> Bool {
        guard let state = hass.states[entityId] else {
            return false
        }
        if domain != nil || hiddenDomains != nil {
            let entityDomain = state.domain
            if let domain, !domain.contains(entityDomain) {
                return false
            }
            if let hiddenDomains, hiddenDomains.contains(entityDomain) {
                return false
            }
        }
        if let deviceClass, !deviceClass.contains(state.deviceClass ?? "none") {
            return false
        }
        let context = hass.context(of: entityId)
        if context.entry?.isHidden == true {
            return false
        }
        if let floor, !floor.contains(context.floor?.floorId) {
            return false
        }
        if let area, !area.contains(context.area?.areaId) {
            return false
        }
        if let device, !device.contains(context.device?.id) {
            return false
        }
        if let label {
            guard let entry = context.entry, entry.labels.contains(where: label.contains) else {
                return false
            }
        }
        if let entityCategory, !entityCategory.contains(context.entry?.entityCategory ?? "none") {
            return false
        }
        if let hiddenPlatform {
            guard let entry = context.entry else {
                return false
            }
            if let platform = entry.platform, hiddenPlatform.contains(platform) {
                return false
            }
        }
        return true
    }
}
