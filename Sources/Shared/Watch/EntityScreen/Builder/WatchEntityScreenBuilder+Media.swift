import Foundation
import HAKit
import SwiftUI

extension WatchEntityScreenBuilder {
    func mediaPlayer() -> WatchEntityScreen {
        func can(_ feature: MediaPlayerFeature) -> Bool { feature.isSupported(by: features) }
        if ["off", "standby"].contains(state) {
            return WatchEntityScreen(
                content: .fill(stateFill(active: false)),
                tap: can(.turnOn) ? call(.turnOn, expectedState: "on") : nil
            )
        }
        let playing = state == "playing"
        let muted = (attributes["is_volume_muted"] as? Bool) ?? false
        let volume = can(.volumeSet) ? double("volume_level").map { ($0 * 100).rounded() } : nil
        let power = can(.turnOff)
            ? button(.power, FrontendStrings.uiCardMediaPlayerTurnOff, call(.turnOff, expectedState: "off")) : nil
        let mute = can(.volumeMute) ? button(
            muted ? .speakerSlashFill : .speakerWave2Fill,
            muted ? FrontendStrings.uiCardMediaPlayerMediaVolumeUnmute : FrontendStrings
                .uiCardMediaPlayerMediaVolumeMute,
            isOn: muted,
            call(.volumeMute, data: ["is_volume_muted": !muted], expectedAttributes: ["is_volume_muted": !muted])
        ) : nil
        let sources = can(.selectSource) && !strings("source_list").isEmpty ? optionsMenu(
            title: L10n.Watch.EntityScreen.source,
            options: strings("source_list"),
            selected: string("source"),
            service: .selectSource,
            key: "source",
            name: { $0 }
        ) : nil
        let soundModes = can(.selectSoundMode) && !strings("sound_mode_list").isEmpty ? optionsMenu(
            title: FrontendStrings.uiCardMediaPlayerSoundMode,
            options: strings("sound_mode_list"),
            selected: string("sound_mode"),
            service: .selectSoundMode,
            key: "sound_mode",
            name: { $0 }
        ) : nil
        let shuffle = (attributes["shuffle"] as? Bool) ?? false
        let level = volume.map {
            WatchEntityLevel(kind: .volume, value: $0, range: 0 ... 100, step: 1)
        }
        let title = string("media_title")
        if let volume, deviceClass == "receiver" || (title == nil && string("entity_picture") == nil) {
            // Nothing to show but the volume, so the volume is the screen.
            let fill = WatchEntityFill(
                icon: muted ? .volumeOffIcon : .volumeHighIcon,
                value: format(volume, fractionDigits: 0),
                unit: "%",
                warning: warning,
                level: volume / 100,
                color: color,
                usesDarkText: Self.usesDarkText(on: color)
            )
            return WatchEntityScreen(
                content: .fill(fill),
                top: moreButton([
                    sources.map { settingItem($0, icon: .importIcon) },
                    soundModes.map { settingItem($0) },
                ]),
                leading: power,
                trailing: mute,
                level: level
            )
        }
        let duration = double("media_duration") ?? 0
        let picture = WatchEntityPicture(
            path: string("entity_picture"),
            icon: icon,
            title: title ?? string("app_name") ?? string("source") ?? stateText,
            subtitle: string("media_artist") ?? (title == nil ? nil : string("app_name") ?? string("source")),
            progress: duration > 0 ? double("media_position").map { min(max($0 / duration, 0), 1) } : nil,
            color: color
        )
        let playPause = button(
            playing ? .pauseFill : .playFill,
            playing ? FrontendStrings.uiCardMediaPlayerMediaPause : FrontendStrings.uiCardMediaPlayerMediaPlay,
            call(.mediaPlayPause, expectedState: playing ? "paused" : "playing")
        )
        let skips = can(.previousTrack) || can(.nextTrack)
        var crownLevel = level
        // The picture doesn't show the volume, so only the crown moves it.
        crownLevel?.isDraggable = false
        return WatchEntityScreen(
            content: .picture(picture),
            top: moreButton([
                sources.map { settingItem($0, icon: .importIcon) },
                soundModes.map { settingItem($0, icon: .musicNoteIcon) },
                can(.shuffleSet) ? .init(
                    id: "shuffle",
                    title: FrontendStrings.uiCardMediaPlayerShuffle,
                    icon: .shuffleVariantIcon,
                    isSelected: shuffle,
                    action: call(.shuffleSet, data: ["shuffle": !shuffle], expectedAttributes: ["shuffle": !shuffle])
                ) : nil,
                skips && can(.turnOff) ? .init(
                    id: "off",
                    title: FrontendStrings.uiCardMediaPlayerTurnOff,
                    icon: .powerIcon,
                    action: call(.turnOff, expectedState: "off")
                ) : nil,
            ]),
            leading: skips ? button(
                .backwardFill,
                FrontendStrings.uiCardMediaPlayerMediaPreviousTrack,
                isEnabled: can(.previousTrack),
                call(.mediaPreviousTrack)
            ) : mute,
            center: playPause,
            trailing: skips ? button(
                .forwardFill,
                FrontendStrings.uiCardMediaPlayerMediaNextTrack,
                isEnabled: can(.nextTrack),
                call(.mediaNextTrack)
            ) : power,
            level: crownLevel
        )
    }

    func picture() -> WatchEntityScreen {
        let proxy = entity.domain == Domain.camera.rawValue ? "camera_proxy" : "image_proxy"
        return WatchEntityScreen(
            content: .picture(.init(
                path: string("entity_picture") ?? "/api/\(proxy)/\(entity.entityId)",
                icon: icon,
                color: Self.restingColor
            )),
            trailing: button(.arrowClockwise, FrontendStrings.uiCommonRefresh, .refresh),
            showsDetails: true
        )
    }

    func alarm() -> WatchEntityScreen {
        let needsCode = string("code_format") != nil
        let armNeedsCode = needsCode && (attributes["code_arm_required"] as? Bool) ?? true
        guard state == "disarmed" else {
            var fill = stateFill(active: true)
            let disarm = command(.alarmDisarm, expectedState: "disarmed")
            fill.footer = WatchEntityButton(
                symbol: .icon(.shieldOffIcon),
                title: FrontendStrings.uiCardAlarmControlPanelDisarm,
                action: needsCode ? .code(disarm) : .call(disarm)
            )
            return WatchEntityScreen(content: .fill(fill))
        }
        let modes: [(Int, Service, String, MaterialDesignIcons, String)] = [
            (1, .alarmArmHome, "armed_home", .shieldHomeIcon, FrontendStrings.uiCardAlarmControlPanelModesArmedHome),
            (2, .alarmArmAway, "armed_away", .shieldLockIcon, FrontendStrings.uiCardAlarmControlPanelModesArmedAway),
            (4, .alarmArmNight, "armed_night", .shieldMoonIcon, FrontendStrings.uiCardAlarmControlPanelModesArmedNight),
            (
                32, .alarmArmVacation, "armed_vacation", .shieldAirplaneIcon,
                FrontendStrings.uiCardAlarmControlPanelModesArmedVacation
            ),
            (
                16, .alarmArmCustomBypass, "armed_custom_bypass", .shieldIcon,
                FrontendStrings.uiCardAlarmControlPanelModesArmedCustomBypass
            ),
        ]
        let tiles = modes.filter { supports($0.0) }.map { mode in
            let arm = command(mode.1, expectedState: "arming")
            return WatchEntityTiles.Tile(
                id: mode.2,
                icon: mode.3,
                title: mode.4,
                action: armNeedsCode ? .code(arm) : .call(arm)
            )
        }
        return WatchEntityScreen(content: .tiles(.init(
            title: stateText,
            tiles: tiles,
            color: color(forState: "armed_away")
        )))
    }
}
