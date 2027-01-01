import AVFoundation
import SwiftUI
#if os(macOS)
import AppKit
#else
import UIKit
#endif

#if os(macOS)
struct CameraHLSPlayerSurface: NSViewRepresentable {
    let player: AVPlayer?

    func makeNSView(context: Context) -> PlayerView {
        PlayerView()
    }

    func updateNSView(_ view: PlayerView, context: Context) {
        view.player = player
    }

    static func dismantleNSView(_ view: PlayerView, coordinator: ()) {
        view.player = nil
    }

    final class PlayerView: NSView {
        var player: AVPlayer? {
            get { (layer as? AVPlayerLayer)?.player }
            set {
                guard player !== newValue else { return }
                (layer as? AVPlayerLayer)?.player = newValue
            }
        }

        override init(frame: NSRect) {
            super.init(frame: frame)
            wantsLayer = true
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }

        override func makeBackingLayer() -> CALayer {
            let layer = AVPlayerLayer()
            layer.backgroundColor = .black
            layer.videoGravity = .resizeAspect
            return layer
        }

        /// The controls drawn over the picture take the clicks.
        override func hitTest(_ point: NSPoint) -> NSView? {
            nil
        }
    }
}
#else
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
#endif

#Preview {
    CameraHLSPlayerSurface(player: nil)
}
