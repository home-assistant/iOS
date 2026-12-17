import Foundation

/// What a media player shows of itself: its buttons, its title and the line under it. Ports of
/// the frontend's helpers in `data/media-player.ts`.
public enum MediaPlayerPresentation {
    /// The buttons of a player in the state it is in: `computeMediaControls`.
    ///
    /// - Parameter isExtended: adds shuffle and repeat, which only the details show.
    /// - Returns: no buttons for a player that cannot be reached, or that is off and cannot be
    ///   turned on.
    public static func buttons(
        entityId: String,
        state: String,
        attributes: [String: Any],
        isExtended: Bool = false
    ) -> [MediaPlayerButton] {
        let known = MediaPlayerState(rawValue: state)
        guard known != .unavailable else {
            return []
        }
        let features = (attributes["supported_features"] as? NSNumber)?.intValue ?? 0
        func supports(_ feature: MediaPlayerFeature) -> Bool {
            feature.isSupported(by: features)
        }
        // A player that cannot tell what it is doing offers every button it has.
        let isAssumed = attributes["assumed_state"] as? Bool == true
        if !EntityStateActivity.isActive(entityId: entityId, state: state), !isAssumed {
            return supports(.turnOn) ? [MediaPlayerButton(control: .turnOn, icon: .powerStandbyIcon)] : []
        }

        var buttons: [MediaPlayerButton] = []
        if isAssumed, supports(.turnOn) {
            buttons.append(MediaPlayerButton(control: .turnOn, icon: .powerOnIcon))
        }
        if supports(.turnOff) {
            buttons.append(MediaPlayerButton(control: .turnOff, icon: isAssumed ? .powerOffIcon : .powerStandbyIcon))
        }
        return buttons + playbackButtons(
            state: known,
            attributes: attributes,
            features: features,
            isAssumed: isAssumed,
            isExtended: isExtended
        )
    }

    /// The buttons that move through what is playing, in the frontend's order: shuffle, previous,
    /// play or pause, stop, next, repeat.
    private static func playbackButtons(
        state: MediaPlayerState?,
        attributes: [String: Any],
        features: Int,
        isAssumed: Bool,
        isExtended: Bool
    ) -> [MediaPlayerButton] {
        func supports(_ feature: MediaPlayerFeature) -> Bool {
            feature.isSupported(by: features)
        }
        let isPlayingOrPaused = state == .playing || state == .paused || isAssumed
        var buttons: [MediaPlayerButton] = []
        if isPlayingOrPaused, supports(.shuffleSet), isExtended {
            let isShuffling = attributes["shuffle"] as? Bool == true
            buttons.append(MediaPlayerButton(
                control: .shuffle,
                icon: isShuffling ? .shuffleIcon : .shuffleDisabledIcon
            ))
        }
        if isPlayingOrPaused, supports(.previousTrack) {
            buttons.append(MediaPlayerButton(control: .previousTrack, icon: .skipPreviousIcon))
        }
        buttons += transportButtons(state: state, features: features, isAssumed: isAssumed)
        if isPlayingOrPaused, supports(.nextTrack) {
            buttons.append(MediaPlayerButton(control: .nextTrack, icon: .skipNextIcon))
        }
        if isPlayingOrPaused, supports(.repeatSet), isExtended {
            let icon: MaterialDesignIcons
            switch (attributes["repeat"] as? String).flatMap(MediaRepeatMode.init(rawValue:)) {
            case .all: icon = .repeatIcon
            case .one: icon = .repeatOnceIcon
            default: icon = .repeatOffIcon
            }
            buttons.append(MediaPlayerButton(control: .repeat, icon: icon))
        }
        return buttons
    }

    /// Play, pause and stop, as far as the player can do each in the state it is in.
    private static func transportButtons(
        state: MediaPlayerState?,
        features: Int,
        isAssumed: Bool
    ) -> [MediaPlayerButton] {
        func supports(_ feature: MediaPlayerFeature) -> Bool {
            feature.isSupported(by: features)
        }
        var buttons: [MediaPlayerButton] = []
        if !isAssumed, state == .on, supports(.play) || supports(.pause) {
            buttons.append(MediaPlayerButton(control: .play, icon: .playPauseIcon))
        }
        if isAssumed || state == .paused || state == .idle, supports(.play) {
            buttons.append(MediaPlayerButton(control: .play, icon: .playIcon))
        }
        if isAssumed || state == .playing, supports(.pause) {
            buttons.append(MediaPlayerButton(control: .pause, icon: .pauseIcon))
        }
        if isAssumed || state == .playing || state == .paused, supports(.stop) {
            buttons.append(MediaPlayerButton(control: .stop, icon: .stopIcon))
        }
        return buttons
    }

    /// The buttons without stop when play or pause is there: stop is then one of the details'
    /// secondary buttons. A player with an assumed state keeps all three.
    /// `removeSecondaryStopControl`.
    public static func withoutSecondaryStop(
        _ buttons: [MediaPlayerButton],
        attributes: [String: Any]
    ) -> [MediaPlayerButton] {
        guard attributes["assumed_state"] as? Bool != true,
              buttons.contains(where: { $0.control == .play || $0.control == .pause }) else {
            return buttons
        }
        return buttons.filter { $0.control != .stop }
    }

    /// What a button sends with its action, beside the player it is for: `handleMediaControlClick`.
    public static func data(for control: MediaPlayerControl, attributes: [String: Any]) -> [String: HADashboardValue] {
        switch control {
        case .shuffle:
            return ["shuffle": .bool(attributes["shuffle"] as? Bool != true)]
        case .repeat:
            let mode = (attributes["repeat"] as? String).flatMap(MediaRepeatMode.init(rawValue:))
            // A mode the app does not know turns repeating off, as in the frontend.
            return ["repeat": .string((mode?.next ?? .off).rawValue)]
        default:
            return [:]
        }
    }

    /// The line under the title, which depends on what kind of thing is playing:
    /// `computeMediaDescription`.
    public static func description(attributes: [String: Any]) -> String {
        func text(_ attribute: String) -> String? {
            switch attributes[attribute] {
            case let value as String: value.isEmpty ? nil : value
            case let value as NSNumber: value.stringValue
            default: nil
            }
        }
        switch (attributes["media_content_type"] as? String).flatMap(MediaContentType.init(rawValue:)) {
        case .music, .image:
            return text("media_artist") ?? ""
        case .playlist:
            return text("media_playlist") ?? text("media_artist") ?? ""
        case .tvShow:
            var title = text("media_series_title") ?? ""
            if let season = text("media_season") {
                title += " S\(season)"
                if let episode = text("media_episode") {
                    title += "E\(episode)"
                }
            }
            return title
        case .channel:
            return text("media_channel") ?? ""
        case nil:
            return text("app_name") ?? ""
        }
    }

    /// A title fit to show: an address is cut down to its last component, without what signs it.
    /// `cleanupMediaTitle`.
    public static func title(_ title: String?) -> String? {
        guard let title, !title.isEmpty else {
            return nil
        }
        var clean = title
        if let signature = title.range(of: "?authSig="), signature.lowerBound > title.startIndex {
            clean = String(title[..<signature.lowerBound])
        }
        if clean.hasPrefix("http") {
            let last = clean.split(separator: "/", omittingEmptySubsequences: false).last.map(String.init) ?? clean
            clean = last.removingPercentEncoding ?? last
        }
        return clean
    }

    /// Whether the player has a position worth a progress bar: it is playing or paused, and says
    /// how long what it plays is and how far in it is.
    public static func showsProgress(state: String, attributes: [String: Any]) -> Bool {
        let known = MediaPlayerState(rawValue: state)
        return (known == .playing || known == .paused)
            && attributes["media_duration"] != nil && attributes["media_position"] != nil
    }

    /// How far into what it plays the player is, in seconds: `getCurrentProgress`. While playing,
    /// the position it last gave moves on with the clock.
    public static func position(state: String, attributes: [String: Any], updatedAt: Date?, now: Date) -> Double {
        let position = (attributes["media_position"] as? NSNumber)?.doubleValue ?? 0
        guard MediaPlayerState(rawValue: state) == .playing, let updatedAt else {
            return position
        }
        // A clock a little ahead on the server would otherwise start the bar before zero.
        return max(position + now.timeIntervalSince(updatedAt), 0)
    }
}
