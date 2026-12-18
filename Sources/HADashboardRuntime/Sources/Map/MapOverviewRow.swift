import Foundation

/// A row of the map dashboard's overview drawer: a person, a device or a zone.
public struct MapOverviewRow: Identifiable, Equatable, Sendable {
    public let entityId: String
    public let name: String
    /// Whether it is the person of the user looking, named "Me".
    public let isMe: Bool
    /// Whether it says where it is; a person who does not is listed in the secondary colour.
    public let isLocated: Bool
    /// A person's initials, of up to three words.
    public let initials: String
    /// Its state, written as the user reads it.
    public let stateText: String
    public let lastUpdated: Date
    /// How many people a zone holds.
    public let peopleCount: Int?
    /// A zone's colour.
    public let color: MapPlace.Color?
    /// A zone's own icon, as the server names it.
    public let icon: String?

    public var id: String { entityId }

    public init(
        entityId: String,
        name: String,
        isMe: Bool = false,
        isLocated: Bool = true,
        initials: String,
        stateText: String,
        lastUpdated: Date,
        peopleCount: Int? = nil,
        color: MapPlace.Color? = nil,
        icon: String? = nil
    ) {
        self.entityId = entityId
        self.name = name
        self.isMe = isMe
        self.isLocated = isLocated
        self.initials = initials
        self.stateText = stateText
        self.lastUpdated = lastUpdated
        self.peopleCount = peopleCount
        self.color = color
        self.icon = icon
    }
}
