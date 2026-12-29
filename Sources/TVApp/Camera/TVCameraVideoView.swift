import LiveKitWebRTC
import SwiftUI

/// The picture of a camera's WebRTC stream.
struct TVCameraVideoView: UIViewRepresentable {
    let peer: TVCameraPeer

    func makeUIView(context: Context) -> LKRTCMTLVideoView {
        let view = LKRTCMTLVideoView()
        view.videoContentMode = .scaleAspectFit
        peer.render(to: view)
        return view
    }

    func updateUIView(_ view: LKRTCMTLVideoView, context: Context) {}
}
