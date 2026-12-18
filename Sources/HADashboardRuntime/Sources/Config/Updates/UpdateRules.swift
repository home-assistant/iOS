import Foundation
import HADashboardStrategies
import HAKit

/// The frontend's rules for update entities (`data/update.ts`): which are available, which can
/// be installed from here, which were skipped, and in which order they are listed.
public enum UpdateRules {
    /// The titles the Supervisor gives Home Assistant's own updates: not translated, so the
    /// frontend tells them by these.
    public enum SystemTitle: String, CaseIterable, Sendable {
        case core = "Home Assistant Core"
        case operatingSystem = "Home Assistant Operating System"
        case supervisor = "Home Assistant Supervisor"
    }

    /// The integration the apps' updates come from.
    public static let appsDomain = "hassio"

    public static func supports(_ feature: UpdateEntityFeature, _ entity: HAEntity) -> Bool {
        let features = (entity.attributes.dictionary["supported_features"] as? NSNumber)?.intValue ?? 0
        return features & feature.rawValue != 0
    }

    private static func string(_ entity: HAEntity, _ attribute: String) -> String? {
        (entity.attributes.dictionary[attribute] as? String).flatMap { $0.isEmpty ? nil : $0 }
    }

    /// `isSystemUpdate`: Home Assistant Core, its Operating System or its Supervisor.
    public static func isSystem(_ entity: HAEntity) -> Bool {
        string(entity, "title").flatMap(SystemTitle.init(rawValue:)) != nil
    }

    /// `updateAvailable`: on, or skipped when skipped updates are shown.
    public static func isAvailable(_ entity: HAEntity, showsSkipped: Bool) -> Bool {
        entity.state == "on" || (showsSkipped && string(entity, "skipped_version") != nil)
    }

    public static func canInstall(_ entity: HAEntity, showsSkipped: Bool) -> Bool {
        isAvailable(entity, showsSkipped: showsSkipped) && supports(.install, entity)
    }

    public static func canNotInstall(_ entity: HAEntity, showsSkipped: Bool) -> Bool {
        isAvailable(entity, showsSkipped: showsSkipped) && !supports(.install, entity)
    }

    /// The latest version is the one the user skipped.
    public static func latestVersionIsSkipped(_ entity: HAEntity) -> Bool {
        guard let latest = string(entity, "latest_version") else {
            return false
        }
        return string(entity, "skipped_version") == latest
    }

    public static func isInstalling(_ entity: HAEntity) -> Bool {
        if let flag = entity.attributes.dictionary["in_progress"] as? Bool {
            return flag
        }
        // Older servers say how far along it is instead.
        return (entity.attributes.dictionary["in_progress"] as? NSNumber).map { $0.doubleValue > 0 } ?? false
    }

    /// `filterUpdateEntities`: Core, then the Operating System, then the Supervisor, then the rest
    /// by title (or name).
    public static func sorted(_ entities: [HAEntity], presenter: DashboardEntityPresenter) -> [HAEntity] {
        func rank(_ entity: HAEntity) -> Int {
            string(entity, "title").flatMap(SystemTitle.init(rawValue:))
                .flatMap { SystemTitle.allCases.firstIndex(of: $0) } ?? SystemTitle.allCases.count
        }
        func title(_ entity: HAEntity) -> String {
            string(entity, "title") ?? presenter.name(entityId: entity.entityId, entity: entity)
        }
        // The server's order of its states, which the frontend's sort keeps for equal titles.
        let order = Dictionary(
            presenter.hass.entityOrder.enumerated().map { ($1, $0) },
            uniquingKeysWith: { first, _ in first }
        )
        return entities.sorted { lhs, rhs in
            let left = rank(lhs), right = rank(rhs)
            if left != right {
                return left < right
            }
            switch title(lhs).localizedCaseInsensitiveCompare(title(rhs)) {
            case .orderedAscending: return true
            case .orderedDescending: return false
            // The same title: in the server's order, as the frontend keeps it.
            case .orderedSame:
                let leftOrder = order[lhs.entityId] ?? .max, rightOrder = order[rhs.entityId] ?? .max
                return leftOrder != rightOrder ? leftOrder < rightOrder : lhs.entityId < rhs.entityId
            }
        }
    }

    /// A row of `ha-config-updates`: its device's name and area (none for a service), what it
    /// installs, and how far it is.
    public static func row(_ entity: HAEntity, presenter: DashboardEntityPresenter) -> UpdateRow {
        let hass = presenter.hass
        let device = hass.entities[entity.entityId]?.deviceId.flatMap { hass.devices[$0] }
        let hasArea = device.map { !$0.isService } ?? false
        let areaName = device?.areaId.flatMap { areaId in hass.areas.first { $0.areaId == areaId }?.name }
        let progress = supports(.progress, entity)
            ? (entity.attributes.dictionary["update_percentage"] as? NSNumber)?.doubleValue
            : nil
        return UpdateRow(
            entityId: entity.entityId,
            name: device?.displayName ?? presenter.name(entityId: entity.entityId, entity: entity),
            areaName: hasArea ? areaName : nil,
            hasArea: hasArea,
            title: string(entity, "title"),
            latestVersion: string(entity, "latest_version"),
            isSkipped: string(entity, "skipped_version") != nil,
            isInstalling: isInstalling(entity),
            progress: progress
        )
    }
}
