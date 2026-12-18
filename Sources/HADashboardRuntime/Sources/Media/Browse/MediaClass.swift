/// What a browsable media item is, as the server classes it (`media_class`), with how the frontend
/// shows a folder of them: `MediaClassBrowserSettings`.
public enum MediaClass: String, CaseIterable, Sendable {
    case album
    case app
    case artist
    case channel
    case composer
    case contributingArtist = "contributing_artist"
    case directory
    case episode
    case game
    case genre
    case image
    case movie
    case music
    case playlist
    case podcast
    case season
    case track
    case tvShow = "tv_show"
    case url
    case video
    /// A class this version of the app does not know, shown as a folder.
    case unknown

    public init(serverValue: String?) {
        self = serverValue.flatMap(MediaClass.init(rawValue:)) ?? .unknown
    }

    public var icon: MaterialDesignIcons {
        switch self {
        case .album: .albumIcon
        case .app: .applicationIcon
        case .artist, .contributingArtist: .accountMusicIcon
        case .channel, .episode, .season, .tvShow: .televisionClassicIcon
        case .composer: .accountMusicOutlineIcon
        case .directory, .unknown: .folderIcon
        case .game: .gamepadVariantIcon
        case .genre: .dramaMasksIcon
        case .image: .imageIcon
        case .movie: .movieIcon
        case .music: .musicIcon
        case .playlist: .playlistMusicIcon
        case .podcast: .podcastIcon
        case .track: .fileMusicIcon
        case .url: .webIcon
        case .video: .videoIcon
        }
    }

    /// How a folder whose children are of this class lays them out.
    public var layout: MediaBrowseLayout {
        switch self {
        case .music, .track, .url, .unknown: .list
        default: .grid
        }
    }

    /// Whether its pictures are taller than wide, as a film's poster is.
    public var isPortrait: Bool {
        switch self {
        case .channel, .episode, .game, .movie, .season, .tvShow: true
        default: false
        }
    }

    /// Whether a list row shows the item's own picture rather than the class's icon.
    public var showsListImages: Bool {
        switch self {
        case .album, .podcast, .game, .track, .tvShow, .url, .unknown: false
        default: true
        }
    }
}
