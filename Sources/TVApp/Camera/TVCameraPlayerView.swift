import AVFoundation
import SwiftUI
import UIKit

/// The picture of a camera's HLS stream. It has no controls: a camera is live, and the remote's Back
/// button leaves it at once.
struct TVCameraPlayerView: UIViewRepresentable {
    final class LayerView: UIView {
        override static var layerClass: AnyClass { AVPlayerLayer.self }
    }

    let player: AVPlayer

    func makeUIView(context: Context) -> LayerView {
        let view = LayerView()
        let layer = view.layer as? AVPlayerLayer
        layer?.player = player
        layer?.videoGravity = .resizeAspect
        return view
    }

    func updateUIView(_ view: LayerView, context: Context) {}
}
