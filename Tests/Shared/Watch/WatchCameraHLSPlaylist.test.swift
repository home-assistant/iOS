import Foundation
@testable import Shared
import Testing

/// What the watch reads from a camera's playlists when it downloads the stream itself.
struct WatchCameraHLSPlaylistTests {
    private let multivariantURL = URL(string: "https://homeassistant.invalid:8123/api/hls/token/master_playlist.m3u8")!
    private let mediaURL = URL(string: "https://homeassistant.invalid:8123/api/hls/token/playlist.m3u8")!

    private func url(_ path: String) -> URL {
        URL(string: "https://homeassistant.invalid:8123/api/hls/token/\(path)")!
    }

    /// What Home Assistant serves: low-latency HLS, with the parts of each segment listed as well.
    private let media = """
    #EXTM3U
    #EXT-X-VERSION:6
    #EXT-X-INDEPENDENT-SEGMENTS
    #EXT-X-MAP:URI="init.mp4"
    #EXT-X-TARGETDURATION:6
    #EXT-X-MEDIA-SEQUENCE:3
    #EXT-X-PART-INF:PART-TARGET=1.000
    #EXT-X-PART:DURATION=0.933,URI="./segment/3.0.m4s",INDEPENDENT=YES
    #EXT-X-PART:DURATION=0.933,URI="./segment/3.1.m4s"
    #EXT-X-PROGRAM-DATE-TIME:2026-12-31T20:18:05.377Z
    #EXTINF:6.000,
    ./segment/3.m4s
    #EXT-X-PART:DURATION=0.933,URI="./segment/4.0.m4s",INDEPENDENT=YES
    #EXTINF:6.000,
    ./segment/4.m4s
    #EXT-X-PART:DURATION=0.933,URI="./segment/5.0.m4s",INDEPENDENT=YES
    #EXT-X-PRELOAD-HINT:TYPE=PART,URI="./segment/5.1.m4s"
    """

    @Test func theMultivariantPlaylistLeadsToItsOnlyVariant() {
        let multivariant = """
        #EXTM3U
        #EXT-X-STREAM-INF:BANDWIDTH=5543803,CODECS="avc1.42c01f,mp4a.40.2"
        playlist.m3u8

        """

        #expect(WatchCameraHLSPlaylist.variantURL(multivariant: multivariant, url: multivariantURL) == mediaURL)
        #expect(WatchCameraHLSPlaylist.variantURL(multivariant: "#EXTM3U", url: multivariantURL) == nil)
    }

    /// Only whole segments: each one, after the initialization section, is a file the player plays.
    @Test func theMediaPlaylistGivesItsInitializationAndWholeSegments() {
        let playlist = WatchCameraHLSPlaylist(media: media, url: mediaURL)

        #expect(playlist == WatchCameraHLSPlaylist(
            initializationURL: url("init.mp4"),
            segmentURLs: [url("segment/3.m4s"), url("segment/4.m4s")]
        ))
    }

    @Test func aPlaylistWithoutAMapHasNoInitialization() {
        let playlist = WatchCameraHLSPlaylist(
            media: "#EXTM3U\n#EXT-X-MAP:BYTERANGE=\"1@0\"\n#EXTINF:6.0,\na.ts",
            url: mediaURL
        )

        #expect(playlist.initializationURL == nil)
        #expect(playlist.segmentURLs == [url("a.ts")])
    }

    /// The stream is live: what came before the newest segment is already past.
    @Test func theFirstTimeOnlyTheNewestSegmentIsPlayed() {
        let playlist = WatchCameraHLSPlaylist(media: media, url: mediaURL)

        #expect(WatchCameraHLSPlaylist.newSegments(in: playlist, after: []) == [url("segment/4.m4s")])
        #expect(
            WatchCameraHLSPlaylist.newSegments(in: .init(initializationURL: nil, segmentURLs: []), after: [])
                .isEmpty
        )
    }

    @Test func afterThatEverySegmentNotPlayedYetIs() {
        let playlist = WatchCameraHLSPlaylist(
            initializationURL: url("init.mp4"),
            segmentURLs: [url("segment/3.m4s"), url("segment/4.m4s"), url("segment/5.m4s"), url("segment/6.m4s")]
        )

        let next = WatchCameraHLSPlaylist.newSegments(in: playlist, after: [url("segment/4.m4s"), url("segment/3.m4s")])

        #expect(next == [url("segment/5.m4s"), url("segment/6.m4s")])
    }

    @Test func playlistsAreReadOftenAndFailuresAreToleratedAFewTimes() {
        #expect(WatchCameraStream.playlistInterval == 1)
        #expect(WatchCameraStream.failureLimit == 3)
    }
}
