import AVFoundation
import SwiftUI
import UIKit

struct CameraHLSPlayerSurface: UIViewRepresentable {
    let player: AVPlayer?

    func makeUIView(context: Context) -> PlayerView {
        PlayerView()
    }

    func updateUIView(_ view: PlayerView, context: Context) {
        view.player = player
    }

    static func dismantleUIView(_ view: PlayerView, coordinator: ()) {
        view.player = nil
    }

    final class PlayerView: UIView {
        override class var layerClass: AnyClass {
            AVPlayerLayer.self
        }

        var player: AVPlayer? {
            get { (layer as? AVPlayerLayer)?.player }
            set {
                guard player !== newValue else { return }
                (layer as? AVPlayerLayer)?.player = newValue
            }
        }

        override init(frame: CGRect) {
            super.init(frame: frame)
            backgroundColor = .black
            isUserInteractionEnabled = false
            (layer as? AVPlayerLayer)?.videoGravity = .resizeAspect
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }
    }
}

#Preview {
    CameraHLSPlayerSurface(player: nil)
}
