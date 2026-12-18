import HAKit

/// Where what is picked in the media browser plays: on this device, through the server's media
/// sources, or on one of the server's media players.
public enum MediaBrowsePlayer: Hashable, Sendable {
    case thisDevice
    case entity(String)

    /// The frontend's name for this device in an address: `/media-browser/browser`.
    public static let thisDeviceAddress = "browser"

    /// The player an address names (`/media-browser/<player>/…`), this device when it names none.
    public init(addressComponent: String?) {
        guard let component = addressComponent, !component.isEmpty, component != Self.thisDeviceAddress else {
            self = .thisDevice
            return
        }
        self = .entity(component)
    }

    public var addressComponent: String {
        switch self {
        case .thisDevice: Self.thisDeviceAddress
        case let .entity(entityId): entityId
        }
    }

    /// The media players that can be browsed, by name.
    public static func players(in entities: [HAEntity], name: (HAEntity) -> String) -> [HAEntity] {
        entities
            .filter { $0.domain == Domain.mediaPlayer.rawValue && $0.state != Domain.State.unavailable.rawValue }
            .filter { MediaPlayerFeature.browseMedia.isSupported(by: DashboardEntityAttributes($0).supportedFeatures) }
            .sorted { name($0).localizedStandardCompare(name($1)) == .orderedAscending }
    }
}
