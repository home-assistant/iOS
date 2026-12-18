import Foundation
@testable import HADashboardRuntime
import HAKit
import Testing

/// The media browser's items, players, and what picking an item does.
struct MediaBrowseTests {
    @Test func aFolderIsReadAsTheServerSendsIt() throws {
        let folder = try #require(MediaBrowseItem(value: .object([
            "title": .string("Popular"),
            "media_class": .string("directory"),
            "media_content_type": .string("app"),
            "media_content_id": .string("media-source://radio_browser/popular"),
            "children_media_class": .string("music"),
            "can_play": .bool(false),
            "can_expand": .bool(true),
            "not_shown": .number(2),
            "children": .array([
                .object([
                    "title": .string("Station"),
                    "media_class": .string("music"),
                    "media_content_type": .string("audio/mpeg"),
                    "media_content_id": .string("media-source://radio_browser/abc"),
                    "can_play": .bool(true),
                    "can_expand": .bool(false),
                    "thumbnail": .string("https://example.com/logo.png"),
                ]),
                .object(["media_class": .string("music")]),
            ]),
        ])))
        #expect(folder.childrenMediaClass == .music)
        #expect(folder.childrenLayout == .list)
        #expect(folder.notShown == 2)
        // A child without a title is not an item.
        #expect(folder.children == [MediaBrowseItem(
            title: "Station",
            contentType: "audio/mpeg",
            contentId: "media-source://radio_browser/abc",
            mediaClass: .music,
            canPlay: true,
            thumbnail: "https://example.com/logo.png"
        )])
    }

    @Test func eachClassHasTheFrontendsLayoutAndAnUnknownOneIsAFolder() {
        #expect(MediaClass(serverValue: "tv_show") == .tvShow)
        #expect(MediaClass(serverValue: "hologram") == .unknown)
        #expect(MediaClass.unknown.icon.name == MaterialDesignIcons.folderIcon.name)
        #expect(MediaClass.allCases.filter { $0.layout == .list } == [.music, .track, .url, .unknown])
        #expect(MediaClass.allCases.filter(\.isPortrait) == [.channel, .episode, .game, .movie, .season, .tvShow])
        #expect(MediaClass.allCases.map(\.rawValue) == [
            "album", "app", "artist", "channel", "composer", "contributing_artist", "directory", "episode", "game",
            "genre", "image", "movie", "music", "playlist", "podcast", "season", "track", "tv_show", "url", "video",
            "unknown",
        ])
    }

    @Test func thePlayerIsNamedInTheAddressAndThisDeviceByDefault() {
        #expect(MediaBrowsePlayer(addressComponent: nil) == .thisDevice)
        #expect(MediaBrowsePlayer(addressComponent: "browser") == .thisDevice)
        #expect(MediaBrowsePlayer(addressComponent: "media_player.kitchen") == .entity("media_player.kitchen"))
        #expect(MediaBrowsePlayer.entity("media_player.kitchen").addressComponent == "media_player.kitchen")
    }

    @Test func onlyAvailablePlayersThatBrowseAreOffered() throws {
        let entities = try [
            #require(Fixtures.entity("media_player.b", "idle", ["supported_features": 131_072])),
            #require(Fixtures.entity("media_player.a", "playing", ["supported_features": 131_072 | 512])),
            #require(Fixtures.entity("media_player.c", "idle", ["supported_features": 512])),
            #require(Fixtures.entity("media_player.d", "unavailable", ["supported_features": 131_072])),
            #require(Fixtures.entity("light.e", "on", ["supported_features": 131_072])),
        ]
        #expect(MediaBrowsePlayer.players(in: entities) { $0.entityId }.map(\.entityId) == [
            "media_player.a", "media_player.b",
        ])
    }

    @Test func pickingPlaysOnThePlayerOrHereOrShowsTheCamera() {
        let track = MediaBrowseItem(
            title: "Song",
            contentType: "music",
            contentId: "media-source://media_source/local/song.mp3",
            mediaClass: .track,
            canPlay: true
        )
        #expect(MediaPick(item: track, player: .entity("media_player.kitchen")) == .playOnEntity(
            entityId: "media_player.kitchen",
            data: [
                "media_content_id": .string("media-source://media_source/local/song.mp3"),
                "media_content_type": .string("music"),
            ]
        ))
        #expect(MediaPick(item: track, player: .thisDevice) == .resolveAndPlayHere(
            contentId: "media-source://media_source/local/song.mp3"
        ))

        let message = MediaBrowseItem(
            title: "Hello",
            contentType: "provider",
            contentId: "media-source://tts/cloud?message=Hello",
            mediaClass: .app,
            canPlay: true
        )
        guard case let .playOnEntity(_, data) = MediaPick(item: message, player: .entity("media_player.kitchen")) else {
            Issue.record("A message plays on the player")
            return
        }
        #expect(data["announce"] == .bool(true))

        let camera = MediaBrowseItem(
            title: "Door",
            contentType: "app",
            contentId: "media-source://camera/camera.door",
            mediaClass: .video,
            canPlay: true
        )
        #expect(MediaPick(item: camera, player: .thisDevice) == .showCamera(entityId: "camera.door"))
    }

    @Test func aResolvedAddressSaysWhetherItIsAPicture() {
        #expect(ResolvedMedia(value: .object([
            "url": .string("/media/local/a.jpg?authSig=x"),
            "mime_type": .string("image/jpeg"),
        ]))?.isImage == true)
        #expect(ResolvedMedia(value: .object(["mime_type": .string("audio/mpeg")])) == nil)
    }
}
