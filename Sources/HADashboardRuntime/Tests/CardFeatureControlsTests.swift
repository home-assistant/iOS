import Foundation
@testable import HADashboardRuntime
import HAKit
import Testing

/// The playback buttons and the mode pickers a tile's features draw.
struct CardFeatureControlsTests {
    /// Play, pause, previous, next, turn on and off.
    private static let playerFeatures = 1 | 16 | 32 | 128 | 256 | 16384

    @Test func aPlayerShowsPowerTracksAndPlayPauseByDefault() throws {
        let playing = try #require(Fixtures.entity(
            "media_player.kitchen", "playing", ["supported_features": Self.playerFeatures]
        ))
        #expect(MediaPlayerPlayback.buttons(of: playing, controls: nil) == [
            MediaPlayerPlaybackButton(control: .power, icon: .powerStandbyIcon, service: .turnOff, isDisabled: false),
            MediaPlayerPlaybackButton(
                control: .previousTrack, icon: .skipPreviousIcon, service: .mediaPreviousTrack, isDisabled: false
            ),
            MediaPlayerPlaybackButton(control: .playPause, icon: .pauseIcon, service: .mediaPause, isDisabled: false),
            MediaPlayerPlaybackButton(
                control: .nextTrack, icon: .skipNextIcon, service: .mediaNextTrack, isDisabled: false
            ),
        ])

        let idle = try #require(Fixtures.entity(
            "media_player.kitchen", "idle", ["supported_features": Self.playerFeatures]
        ))
        // Nothing to skip while idle; hidden when the feature hides what cannot be used.
        #expect(MediaPlayerPlayback.buttons(of: idle, controls: nil).map(\.isDisabled) == [false, true, false, true])
        #expect(MediaPlayerPlayback.buttons(of: idle, controls: nil, hidesDisabledControls: true)
            .map(\.control) == [.power, .playPause])
    }

    @Test func aNarrowCardDropsTheTrackButtonsAndUnsupportedControlsAreLeftOut() throws {
        let player = try #require(Fixtures.entity("media_player.tv", "paused", [
            "supported_features": Self.playerFeatures | 262_144,
            "repeat": "one",
        ]))
        #expect(MediaPlayerPlayback.buttons(of: player, controls: nil, isNarrow: true)
            .map(\.control) == [.power, .playPause])
        // Shuffle is not supported; a name the app does not know is skipped.
        let buttons = MediaPlayerPlayback.buttons(of: player, controls: ["shuffle", "repeat", "dance"])
        #expect(buttons == [MediaPlayerPlaybackButton(
            control: .repeat, icon: .repeatOnceIcon, service: .repeatSet, data: ["repeat": .string("all")],
            isDisabled: false
        )])
    }

    @Test func aPlayerThatAssumesItsStateGetsAButtonForEach() {
        #expect(MediaPlayerPlaybackControl.defaults(isAssumed: true).map(\.rawValue) == [
            "turn_on", "turn_off", "media_previous_track", "media_play", "media_pause", "media_next_track",
        ])
        #expect(MediaPlayerPlaybackControl.allCases.map(\.rawValue) == [
            "turn_on", "turn_off", "power", "media_play", "media_pause", "media_play_pause", "media_stop",
            "media_previous_track", "media_next_track", "volume_down", "volume_up", "volume_mute", "shuffle",
            "repeat",
        ])
    }

    @Test func aFanPresetIsPickedFromItsModesLimitedToTheChosenOnes() throws {
        let mode = try #require(ModeSelectFeature(kind: .fanPresetModes))
        let fan = try #require(Fixtures.entity("fan.purifier", "on", [
            "supported_features": 8,
            "preset_modes": ["auto", "sleep", "turbo"],
            "preset_mode": "sleep",
        ]))
        #expect(mode.supports(fan))
        #expect(mode.value(of: fan) == "sleep")
        #expect(mode.modes(of: fan, chosen: ["turbo", "eco", "auto"]) == ["turbo", "auto"])
        #expect(mode.data(for: "turbo") == ["preset_mode": .string("turbo")])
        #expect(mode.actionDomain(for: fan) == .fan)
        #expect(!mode.drawsIcons(style: nil))
        #expect(mode.drawsIcons(style: .icons))

        let plain = try #require(Fixtures.entity("fan.plain", "on", ["preset_modes": ["auto"]]))
        #expect(!mode.supports(plain))
    }

    @Test func aThermostatsModesAreItsStateOffFirstAndDrawnAsIcons() throws {
        let mode = try #require(ModeSelectFeature(kind: .climateHvacModes))
        let climate = try #require(Fixtures.entity("climate.office", "heat", [
            "hvac_modes": ["auto", "heat", "off", "cool"],
        ]))
        #expect(mode.value(of: climate) == "heat")
        #expect(mode.modes(of: climate, chosen: nil) == ["off", "cool", "heat", "auto"])
        #expect(mode.drawsIcons(style: nil))
        #expect(mode.data(for: "cool") == ["hvac_mode": .string("cool")])
    }

    @Test func aSelectSetsItsOptionThroughItsOwnDomainAndNeverAsIcons() throws {
        let mode = try #require(ModeSelectFeature(kind: .selectOptions))
        let select = try #require(Fixtures.entity("input_select.ventilation", "Auto", [
            "options": ["Auto", "Low", "High"],
        ]))
        #expect(mode.supports(select))
        #expect(mode.value(of: select) == "Auto")
        #expect(mode.actionDomain(for: select) == .inputSelect)
        #expect(mode.data(for: "Low") == ["option": .string("Low")])
        #expect(!mode.drawsIcons(style: .icons))
        #expect(ModeSelectFeature(kind: .lightBrightness) == nil)
    }
}
