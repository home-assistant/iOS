import Foundation
import HADashboardKit

/// What the entity registry says about one entity: the frontend's `EntityRegistryDisplayEntry`.
public struct DashboardEntityRegistryEntry: Equatable, Sendable {
    public let entityId: String
    public let deviceId: String?
    /// The entity's own area. Without one it is in its device's.
    public let areaId: String?
    public let platform: String?
    /// `config` or `diagnostic`. `nil` is a primary entity.
    public let entityCategory: String?
    public let isHidden: Bool
    public let labels: [String]
    /// The entity's own name, without its device's in front.
    public let name: String?
    public let hasEntityName: Bool
    public let icon: String?
    public let displayPrecision: Int?
    /// The key the entity's integration names it by, which is also what its icons are filed under.
    public let translationKey: String?

    public init(
        entityId: String,
        deviceId: String? = nil,
        areaId: String? = nil,
        platform: String? = nil,
        entityCategory: String? = nil,
        isHidden: Bool = false,
        labels: [String] = [],
        name: String? = nil,
        hasEntityName: Bool = false,
        icon: String? = nil,
        displayPrecision: Int? = nil,
        translationKey: String? = nil
    ) {
        self.entityId = entityId
        self.deviceId = deviceId
        self.areaId = areaId
        self.platform = platform
        self.entityCategory = entityCategory
        self.isHidden = isHidden
        self.labels = labels
        self.name = name
        self.hasEntityName = hasEntityName
        self.icon = icon
        self.displayPrecision = displayPrecision
        self.translationKey = translationKey
    }

    /// Reads the reply to `config/entity_registry/list_for_display`, which abbreviates its keys and
    /// sends each entity's category as an index into `entity_categories`.
    public static func list(fromDisplayList value: HADashboardValue) -> [DashboardEntityRegistryEntry] {
        let categories = value["entity_categories"]?.objectValue ?? [:]
        return (value["entities"]?.arrayValue ?? []).compactMap { entry in
            guard let entityId = entry["ei"]?.stringValue else {
                return nil
            }
            return DashboardEntityRegistryEntry(
                entityId: entityId,
                deviceId: entry["di"]?.stringValue,
                areaId: entry["ai"]?.stringValue,
                platform: entry["pl"]?.stringValue,
                entityCategory: entry["ec"]?.stringValue.flatMap { categories[$0]?.stringValue },
                isHidden: entry["hb"]?.boolValue ?? false,
                labels: entry["lb"]?.stringArrayValue ?? [],
                name: entry["en"]?.stringValue,
                hasEntityName: entry["hn"]?.boolValue ?? false,
                icon: entry["ic"]?.stringValue,
                displayPrecision: entry["dp"]?.intValue,
                translationKey: entry["tk"]?.stringValue
            )
        }
    }
}
