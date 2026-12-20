import HAKit

/// A player's volume as the volume features show and set it: the frontend's
/// `hui-media-player-volume-slider-card-feature`, `hui-media-player-volume-buttons-card-feature`
/// and the mute button both draw (`common/media-player-mute-button`).
public enum MediaPlayerVolume {
    /// How far a press of the buttons moves the volume when the feature does not say, out of 100.
    public static let defaultStep: Double = 5

    /// Whether the entity can show a volume feature: a player that can set its volume.
    public static func supports(_ entity: HAEntity) -> Bool {
        entity.domain == Domain.mediaPlayer.rawValue
            && MediaPlayerFeature.volumeSet.isSupported(by: DashboardEntityAttributes(entity).supportedFeatures)
    }

    /// The volume out of 100, rounded, or `nil` for a player that does not say.
    public static func percentage(of entity: HAEntity) -> Double? {
        DashboardEntityAttributes(entity).number("volume_level").map { ($0 * 100).rounded() }
    }

    /// What `volume_set` is sent with to set the volume to `percentage` out of 100.
    public static func data(percentage: Double) -> [String: HADashboardValue] {
        ["volume_level": .number(min(max(percentage, 0), 100) / 100)]
    }

    /// Whether the mute button shows beside the volume: unless the feature turns it off, for a
    /// player that can be muted.
    public static func showsMuteButton(_ entity: HAEntity, option: Bool?) -> Bool {
        (option ?? true)
            && MediaPlayerFeature.volumeMute.isSupported(by: DashboardEntityAttributes(entity).supportedFeatures)
    }

    public static func isMuted(_ entity: HAEntity) -> Bool {
        DashboardEntityAttributes(entity).bool("is_volume_muted") == true
    }

    /// The mute button's icon: a speaker that is struck through while the player is muted.
    public static func muteIcon(isMuted: Bool) -> MaterialDesignIcons {
        isMuted ? .volumeOffIcon : .volumeHighIcon
    }

    /// What `volume_mute` is sent with: the opposite of what the player is now.
    public static func muteData(_ entity: HAEntity) -> [String: HADashboardValue] {
        ["is_volume_muted": .bool(!isMuted(entity))]
    }
}
