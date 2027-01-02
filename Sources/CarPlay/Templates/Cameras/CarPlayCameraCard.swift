#if !os(macOS)
import CarPlay
import Shared
import UIKit

/// The card of a camera: a still of it which, when selected, opens CarPlay's own video player.
@available(iOS 26.4, macOS 26.4, *)
enum CarPlayCameraCard {
    static func element(
        for camera: CarPlayCamera,
        still: UIImage?,
        isVideoSupported: Bool
    ) -> CPListImageRowItemCardElement {
        // CarPlay leaves out the subtitle of cards that play something, so the area is on the image.
        let area = camera.areaName.map {
            CPImageOverlay(
                text: $0,
                textColor: .white,
                backgroundColor: .black.withAlphaComponent(0.6),
                alignment: .leading
            )
        }
        let element = CPListImageRowItemCardElement(
            thumbnail: CPThumbnailImage(
                image: CarPlayCameraCardImage.image(from: still),
                imageOverlay: area,
                sportsOverlay: nil
            ),
            title: camera.name,
            subtitle: camera.isAvailable ? nil : Domain.camera.localizedState(for: Domain.State.unavailable.rawValue),
            tintColor: nil
        )
        element.isEnabled = camera.isAvailable
        // This makes CarPlay open its video player when the card is selected. Where video isn't supported
        // it would open Now Playing instead, on top of the alert explaining that. A live stream has no
        // elapsed time or duration.
        element.playbackConfiguration = isVideoSupported ? CPPlaybackConfiguration(
            preferredPresentation: .video,
            playbackAction: .play,
            elapsedTime: .zero,
            duration: .zero
        ) : nil
        return element
    }
}
#endif
