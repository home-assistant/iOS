import SFSafeSymbols
import Shared
import SwiftUI

protocol AppCameraView {
    var controlsVisible: Binding<Bool> { get set }
    var showLoader: Binding<Bool> { get set }
}

struct WebRTCVideoPlayerView: View, AppCameraView {
    @Environment(\.scenePhase) private var scenePhase

    @StateObject private var viewModel: WebRTCViewPlayerViewModel

    @State private var isVideoPlaying: Bool = false
    var controlsVisible: Binding<Bool>
    var showLoader: Binding<Bool>

    private let server: Server
    private let cameraEntityId: String
    private let cameraName: String?
    private let hasStandIn: Bool
    private let onWebRTCUnsupported: (() -> Void)?
    private let onVideoStarted: (() -> Void)?

    init(
        server: Server,
        cameraEntityId: String,
        cameraName: String? = nil,
        supportsTalkback: Bool = false,
        hasStandIn: Bool = false,
        controlsVisible: Binding<Bool>,
        showLoader: Binding<Bool>,
        viewModel: WebRTCViewPlayerViewModel? = nil,
        onWebRTCUnsupported: (() -> Void)? = nil,
        onVideoStarted: (() -> Void)? = nil
    ) {
        self.server = server
        self.cameraEntityId = cameraEntityId
        self.cameraName = cameraName
        self.hasStandIn = hasStandIn
        self.onWebRTCUnsupported = onWebRTCUnsupported
        self.onVideoStarted = onVideoStarted
        self.controlsVisible = controlsVisible
        self.showLoader = showLoader
        self._viewModel = .init(wrappedValue: viewModel ?? WebRTCViewPlayerViewModel(
            server: server,
            cameraEntityId: cameraEntityId,
            supportsTalkback: supportsTalkback
        ))
    }

    var body: some View {
        WebRTCVideoPlayerControlsView(
            controlsVisible: controlsVisible,
            isTalkbackSupported: viewModel.isTalkbackSupported,
            talkbackState: viewModel.talkbackState,
            talkbackError: viewModel.talkbackError,
            isMuted: viewModel.isMuted,
            onToggleTalkback: viewModel.toggleTalkback,
            onToggleMute: viewModel.toggleMute
        ) {
            CameraZoomableView(controlsVisible: controlsVisible) {
                WebRTCVideoPlayerViewControllerWrapper(viewModel: viewModel, isVideoPlaying: $isVideoPlaying)
            } overlay: {
                VStack {
                    Image(systemSymbol: .exclamationmarkTriangle)
                        .font(.title)
                        .foregroundStyle(.white)
                    Text(viewModel.failureReason ?? "")
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.gray)
                        .padding()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .opacity(viewModel.failureReason != nil ? 1.0 : 0.0)
                .animation(.easeInOut, value: viewModel.failureReason)
            }
        }
        .onChange(of: viewModel.isWebRTCUnsupported) { if $0 { onWebRTCUnsupported?() } }
        // Any WebRTC failure (ICE failure, signaling error, timeout) cascades to the next
        // streaming method — HLS works remotely where a TURN-less WebRTC path can't.
        // Unsupported-camera failures already cascade via `isWebRTCUnsupported` above.
        .onChange(of: viewModel.didFail) { if $0, !viewModel.isWebRTCUnsupported { onWebRTCUnsupported?() } }
        .onChange(of: viewModel.showLoader) { showLoader.wrappedValue = $0 }
        .onChange(of: isVideoPlaying) { if $0 { onVideoStarted?() } }
        // The frontend player keeps a hidden stream alive briefly and starts a new one when the
        // page comes back; the peer connection here does not survive iOS suspending the app, so
        // returning to a dead stream restarts it rather than leaving a frozen frame on screen.
        .onChange(of: scenePhase) { viewModel.handleScenePhase($0) }
        .onAppear { viewModel.hasStandIn = hasStandIn }
        .onChange(of: hasStandIn) { viewModel.hasStandIn = $0 }
    }
}

#if DEBUG
#Preview {
    WebRTCVideoPlayerView(
        server: ServerFixture.standard,
        cameraEntityId: "camera.front_door",
        cameraName: "Front Door",
        supportsTalkback: true,
        controlsVisible: .constant(true),
        showLoader: .constant(false)
    )
}
#endif
