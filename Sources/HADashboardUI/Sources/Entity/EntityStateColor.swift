import Foundation

/// The colour of an entity in the state it is in, as the names of the theme's variables to try in
/// order: the frontend's `stateColorProperties` (`common/entity/state_color.ts`).
///
/// It answers with names, not colours: a theme decides what each is, and the first one it has
/// wins. `nil` means the domain has no colour of its own, and whoever draws it uses its default.
enum EntityStateColor {
    /// How full a battery has to be for each of its colours.
    private enum BatteryLevel {
        static let high = 70.0
        static let medium = 30.0
    }

    /// - Parameter attributes: the entity's attributes, read for its device class and, for a
    ///   group, its members.
    static func properties(entityId: String, state: String, attributes: [String: Any]) -> [String]? {
        if EntityActivityState(rawValue: state) == .unavailable {
            return [FrontendColors.stateUnavailableColor.rawValue]
        }
        let domain = Domain(entityId: entityId)
        let deviceClass = attributes["device_class"] as? String

        if domain == .sensor, deviceClass == DeviceClass.battery.rawValue, let level = Double(state) {
            if level >= BatteryLevel.high {
                return [FrontendColors.stateSensorBatteryHighColor.rawValue]
            }
            if level >= BatteryLevel.medium {
                return [FrontendColors.stateSensorBatteryMediumColor.rawValue]
            }
            return [FrontendColors.stateSensorBatteryLowColor.rawValue]
        }

        let isActive = EntityStateActivity.isActive(entityId: entityId, state: state)
        // A group of one kind of entity is coloured like that kind.
        if domain == .group {
            let members = attributes["entity_id"] as? [String] ?? []
            let domains = Set(members.map(DashboardEntityState.domain(of:)))
            guard domains.count == 1, let memberDomain = domains.first.flatMap(Domain.init(rawValue:)),
                  memberDomain.hasStateColor else {
                return nil
            }
            return properties(domain: memberDomain, deviceClass: deviceClass, state: state, isActive: isActive)
        }
        guard let domain, domain.hasStateColor else {
            return nil
        }
        return properties(domain: domain, deviceClass: deviceClass, state: state, isActive: isActive)
    }

    /// The frontend's `domainColorProperties`: the device class in this state, the domain in this
    /// state, the domain active or not, then anything active or not.
    static func properties(domain: Domain, deviceClass: String?, state: String, isActive: Bool) -> [String] {
        let stateKey = state.slugified
        let activeKey = isActive ? "active" : "inactive"
        var properties: [String] = []
        if let deviceClass, !deviceClass.isEmpty {
            properties.append("--state-\(domain.rawValue)-\(deviceClass)-\(stateKey)-color")
        }
        properties.append("--state-\(domain.rawValue)-\(stateKey)-color")
        properties.append("--state-\(domain.rawValue)-\(activeKey)-color")
        properties.append("--state-\(activeKey)-color")
        return properties
    }
}
