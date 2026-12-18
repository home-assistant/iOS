import Foundation

/// An update on the updates page (`ha-config-updates`): what it is for, and how far it is.
public struct UpdateRow: Identifiable, Equatable, Sendable {
    public var id: String {
        entityId
    }

    public let entityId: String
    /// Its device's name, or the entity's when it has no device.
    public let name: String
    /// Where its device is: the area's name, `nil` for a device with no area, and none at all for
    /// a service or an update without a device (``hasArea`` is `false`).
    public let areaName: String?
    /// Whether the row says where its device is: not for a service or an update without a device.
    public let hasArea: Bool
    /// What the update installs ("Home Assistant Core").
    public let title: String?
    public let latestVersion: String?
    /// The user skipped a version of it.
    public let isSkipped: Bool
    public let isInstalling: Bool
    /// How far the install is, from 0 to 100, when it says.
    public let progress: Double?

    public init(
        entityId: String,
        name: String,
        areaName: String? = nil,
        hasArea: Bool = false,
        title: String? = nil,
        latestVersion: String? = nil,
        isSkipped: Bool = false,
        isInstalling: Bool = false,
        progress: Double? = nil
    ) {
        self.entityId = entityId
        self.name = name
        self.areaName = areaName
        self.hasArea = hasArea
        self.title = title
        self.latestVersion = latestVersion
        self.isSkipped = isSkipped
        self.isInstalling = isInstalling
        self.progress = progress
    }
}
