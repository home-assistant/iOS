import Foundation
@testable import HADashboardRuntime
import Testing

/// The buttons, title and second line of a media player, as the frontend's `data/media-player.ts`
/// decides them. The button cases are the frontend's own tests.
struct MediaPlayerPresentationTests {
    private static let playPauseStop = MediaPlayerFeature.play.rawValue | MediaPlayerFeature.pause.rawValue
        | MediaPlayerFeature.stop.rawValue

    private func actions(
        _ state: String,
        _ features: Int,
        _ attributes: [String: Any] = [:],
        extended: Bool = true
    ) -> [String] {
        MediaPlayerPresentation.buttons(
            entityId: "media_player.test",
            state: state,
            attributes: attributes.merging(["supported_features": features]) { current, _ in current },
            isExtended: extended
        ).map(\.control.rawValue)
    }

    private func mainActions(_ state: String, _ features: Int, _ attributes: [String: Any] = [:]) -> [String] {
        let attributes = attributes.merging(["supported_features": features]) { current, _ in current }
        return MediaPlayerPresentation.withoutSecondaryStop(
            MediaPlayerPresentation.buttons(
                entityId: "media_player.test",
                state: state,
                attributes: attributes,
                isExtended: true
            ),
            attributes: attributes
        ).map(\.control.rawValue)
    }

    // MARK: - Vocabulary

    @Test func theFeatureBitsAreTheServers() {
        #expect(MediaPlayerFeature.allCases.map(\.rawValue) == [
            1, 2, 4, 8, 16, 32, 128, 256, 512, 1024, 2048, 4096, 8192, 16384, 32768, 65536, 131_072, 262_144,
            524_288, 1_048_576, 2_097_152, 4_194_304,
        ])
    }

    @Test func aButtonIsNamedAfterTheActionItPerforms() {
        #expect(MediaPlayerControl.allCases.map(\.rawValue) == [
            "turn_on", "turn_off", "shuffle_set", "media_previous_track", "media_play", "media_pause", "media_stop",
            "media_next_track", "repeat_set",
        ])
        for control in MediaPlayerControl.allCases {
            #expect(control.service.rawValue == control.rawValue)
        }
    }

    @Test func theStatesAndKindsOfMediaAreSpelledAsTheServerSendsThem() {
        #expect(MediaPlayerState.allCases.map(\.rawValue) == [
            "playing", "paused", "idle", "on", "off", "standby", "buffering", "unavailable", "unknown",
        ])
        #expect(MediaContentType.allCases.map(\.rawValue) == ["music", "image", "playlist", "tvshow", "channel"])
        #expect(MediaRepeatMode.allCases.map(\.rawValue) == ["off", "all", "one"])
    }

    // MARK: - Buttons

    @Test(arguments: [
        ("playing", true, "media_pause"), ("playing", false, "media_pause"),
        ("paused", true, "media_play"), ("paused", false, "media_play"),
    ])
    func stopIsNextToPlayOrPause(state: String, extended: Bool, main: String) {
        #expect(actions(state, Self.playPauseStop, extended: extended) == [main, "media_stop"])
    }

    @Test func aStoppedPlayerHasNoStop() {
        #expect(actions("idle", Self.playPauseStop) == ["media_play"])
    }

    @Test func stopIsTheMainButtonWhenThereIsNoPause() {
        let features = MediaPlayerFeature.play.rawValue | MediaPlayerFeature.stop.rawValue
        #expect(actions("playing", features) == ["media_stop"])
    }

    @Test func anAssumedStateOffersEveryButtonOnce() {
        #expect(actions("playing", Self.playPauseStop, ["assumed_state": true]) == [
            "media_play", "media_pause", "media_stop",
        ])
    }

    @Test func stopLeavesWhenPlayOrPauseIsThere() {
        let supported = Self.playPauseStop | MediaPlayerFeature.turnOff.rawValue
            | MediaPlayerFeature.previousTrack.rawValue | MediaPlayerFeature.nextTrack.rawValue
        #expect(mainActions("playing", supported) == [
            "turn_off", "media_previous_track", "media_pause", "media_next_track",
        ])
        #expect(mainActions("paused", supported) == [
            "turn_off", "media_previous_track", "media_play", "media_next_track",
        ])
    }

    @Test func stopStaysWhenItIsTheOnlyWayToStop() {
        let features = MediaPlayerFeature.play.rawValue | MediaPlayerFeature.stop.rawValue
        #expect(mainActions("playing", features) == ["media_stop"])
    }

    @Test func anAssumedStateKeepsPlayPauseAndStop() {
        #expect(mainActions("playing", Self.playPauseStop, ["assumed_state": true]) == [
            "media_play", "media_pause", "media_stop",
        ])
    }

    @Test func anUnavailablePlayerHasNoButtons() {
        #expect(mainActions("unavailable", Self.playPauseStop).isEmpty)
    }

    @Test func aPlayerThatIsOffCanOnlyBeTurnedOn() {
        #expect(actions("off", Self.playPauseStop | MediaPlayerFeature.turnOn.rawValue) == ["turn_on"])
        #expect(actions("off", Self.playPauseStop).isEmpty)
    }

    @Test func shuffleAndRepeatAreForTheDetailsOnly() {
        let features = Self.playPauseStop | MediaPlayerFeature.shuffleSet.rawValue
            | MediaPlayerFeature.repeatSet.rawValue
        #expect(actions("playing", features, extended: false) == ["media_pause", "media_stop"])
        #expect(actions("playing", features, extended: true) == [
            "shuffle_set", "media_pause", "media_stop", "repeat_set",
        ])
    }

    @Test func shuffleAndRepeatSendWhatTheyChangeTo() {
        #expect(MediaPlayerPresentation.data(for: .shuffle, attributes: ["shuffle": true]) == ["shuffle": false])
        #expect(MediaPlayerPresentation.data(for: .shuffle, attributes: [:]) == ["shuffle": true])
        #expect(MediaPlayerPresentation.data(for: .repeat, attributes: ["repeat": "off"]) == ["repeat": "all"])
        #expect(MediaPlayerPresentation.data(for: .repeat, attributes: ["repeat": "all"]) == ["repeat": "one"])
        #expect(MediaPlayerPresentation.data(for: .repeat, attributes: ["repeat": "one"]) == ["repeat": "off"])
        #expect(MediaPlayerPresentation.data(for: .repeat, attributes: [:]) == ["repeat": "off"])
        #expect(MediaPlayerPresentation.data(for: .play, attributes: [:]).isEmpty)
    }

    // MARK: - Words

    @Test(arguments: [
        (["media_content_type": "music", "media_artist": "Technohead"], "Technohead"),
        (["media_content_type": "playlist", "media_playlist": "Mix", "media_artist": "X"], "Mix"),
        (["media_content_type": "playlist", "media_artist": "X"], "X"),
        (["media_content_type": "channel", "media_channel": "BBC One"], "BBC One"),
        (["media_content_type": "movie", "app_name": "YouTube"], "YouTube"),
        (["app_name": "Netflix"], "Netflix"),
        ([:], ""),
    ] as [([String: String], String)])
    func theSecondLineDependsOnWhatIsPlaying(attributes: [String: String], description: String) {
        #expect(MediaPlayerPresentation.description(attributes: attributes) == description)
    }

    @Test func aShowIsNamedWithItsSeasonAndEpisode() {
        #expect(MediaPlayerPresentation.description(attributes: [
            "media_content_type": "tvshow", "media_series_title": "House of Cards", "media_season": 1,
            "media_episode": 1,
        ]) == "House of Cards S1E1")
        #expect(MediaPlayerPresentation.description(attributes: [
            "media_content_type": "tvshow", "media_series_title": "House of Cards", "media_episode": 3,
        ]) == "House of Cards")
    }

    @Test func aTitleThatIsAnAddressIsCutToItsLastPart() {
        #expect(MediaPlayerPresentation.title("Epic sax guy") == "Epic sax guy")
        #expect(MediaPlayerPresentation.title("https://example.com/media/My%20Song.mp3?authSig=abc") == "My Song.mp3")
        #expect(MediaPlayerPresentation.title("Song?authSig=abc") == "Song")
        #expect(MediaPlayerPresentation.title("") == nil)
        #expect(MediaPlayerPresentation.title(nil) == nil)
    }

    // MARK: - Progress

    @Test func aBarShowsForAPlayerThatSaysWhereItIs() {
        let attributes: [String: Any] = ["media_duration": 300, "media_position": 45]
        #expect(MediaPlayerPresentation.showsProgress(state: "playing", attributes: attributes))
        #expect(MediaPlayerPresentation.showsProgress(state: "paused", attributes: attributes))
        #expect(!MediaPlayerPresentation.showsProgress(state: "idle", attributes: attributes))
        #expect(!MediaPlayerPresentation.showsProgress(state: "playing", attributes: ["media_duration": 300]))
    }

    @Test func thePositionMovesOnlyWhilePlaying() {
        let updatedAt = Date(timeIntervalSince1970: 1000)
        let now = Date(timeIntervalSince1970: 1010)
        let attributes: [String: Any] = ["media_position": 45]
        #expect(MediaPlayerPresentation.position(
            state: "playing", attributes: attributes, updatedAt: updatedAt, now: now
        ) == 55)
        #expect(MediaPlayerPresentation.position(
            state: "paused", attributes: attributes, updatedAt: updatedAt, now: now
        ) == 45)
        // A server clock ahead of the device's does not start the bar before zero.
        #expect(MediaPlayerPresentation.position(
            state: "playing",
            attributes: ["media_position": 2],
            updatedAt: now,
            now: updatedAt
        ) == 0)
    }
}
