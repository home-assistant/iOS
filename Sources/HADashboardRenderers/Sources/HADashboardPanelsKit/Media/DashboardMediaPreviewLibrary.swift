import HADashboardUIKit

/// A small media library with no server behind it, for the media browser's previews, tests and the
/// demo: the server's sources at the root, a folder of albums, and tracks in one of them.
enum DashboardMediaPreviewLibrary {
    static let root = MediaBrowseItem(
        title: "Media",
        contentType: "",
        contentId: "",
        mediaClass: .directory,
        childrenMediaClass: .directory,
        canExpand: true,
        children: [
            folder("My media", id: "media-source://media_source", children: .album),
            folder("Radio Browser", id: "media-source://radio_browser", children: .directory),
            folder("Text-to-speech", id: "media-source://tts", children: .app),
        ]
    )

    static let albums = MediaBrowseItem(
        title: "My media",
        contentType: "",
        contentId: "media-source://media_source",
        mediaClass: .directory,
        childrenMediaClass: .album,
        canExpand: true,
        children: ["Morning", "Evening", "Rain", "Ocean"].map { name in
            MediaBrowseItem(
                title: name,
                contentType: "album",
                contentId: "media-source://media_source/local/\(name)",
                mediaClass: .album,
                childrenMediaClass: .track,
                canPlay: true,
                canExpand: true
            )
        }
    )

    static let tracks = MediaBrowseItem(
        title: "Morning",
        contentType: "album",
        contentId: "media-source://media_source/local/Morning",
        mediaClass: .album,
        childrenMediaClass: .track,
        canPlay: true,
        canExpand: true,
        children: ["Sunrise", "Coffee", "Birds"].enumerated().map { index, name in
            MediaBrowseItem(
                title: "\(index + 1). \(name)",
                contentType: "audio/mpeg",
                contentId: "media-source://media_source/local/Morning/\(name).mp3",
                mediaClass: .track,
                canPlay: true
            )
        },
        notShown: 1
    )

    /// The folder an item opens, or the root.
    static func folder(for item: MediaBrowseItem?) -> MediaBrowseItem {
        switch item?.contentId {
        case albums.contentId: albums
        case let id? where id.hasPrefix("media-source://media_source/local/"): tracks
        default: root
        }
    }

    private static func folder(_ title: String, id: String, children: MediaClass) -> MediaBrowseItem {
        MediaBrowseItem(
            title: title,
            contentType: "app",
            contentId: id,
            mediaClass: .directory,
            childrenMediaClass: children,
            canExpand: true
        )
    }
}
