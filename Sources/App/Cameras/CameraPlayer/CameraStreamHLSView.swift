import AVFoundation
import HADesignSystemKit
import Shared
import SwiftUI

/// A SwiftUI view for playing HLS camera streams.
struct CameraStreamHLSView: View {
    @Environment(\.scenePhase) private var scenePhase

    private let server: Server
    private let cameraEntityId: String
    private let cameraName: String?
    private let onHLSUnsupported: (() -> Void)?
    private let onVideoStarted: (() -> Void)?
    private let controlsVisible: Binding<Bool>?
    private let isMuted: Bool

    @State private var player: AVPlayer?
    /// The asset does not retain its resource loader delegate, so hold it for as long as the player
    /// lives or the stream stops mid-load on a server that needs a client certificate.
    @State private var assetLoader: CameraHLSAssetLoader?
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var hasCalledFallback = false
    @State private var recovery: CameraHLSPlaybackRecovery
    @State private var isUserMuted: Bool

    init(
        server: Server,
        cameraEntityId: String,
        cameraName: String? = nil,
        controlsVisible: Binding<Bool>? = nil,
        isMuted: Bool = false,
        isUserMuted: Bool = false,
        recovery: CameraHLSPlaybackRecovery = CameraHLSPlaybackRecovery(),
        onHLSUnsupported: (() -> Void)? = nil,
        onVideoStarted: (() -> Void)? = nil
    ) {
        self.server = server
        self.cameraEntityId = cameraEntityId
        self.cameraName = cameraName
        self.controlsVisible = controlsVisible
        self.isMuted = isMuted
        self._isUserMuted = State(initialValue: isUserMuted)
        self._recovery = State(initialValue: recovery)
        self.onHLSUnsupported = onHLSUnsupported
        self.onVideoStarted = onVideoStarted
    }

    var body: some View {
        CameraZoomableView(controlsVisible: controlsVisible) {
            CameraHLSPlayerSurface(player: player)
        } overlay: {
            if isLoading {
                CameraStreamLoadingView()
            }

            if let errorMessage, onHLSUnsupported == nil {
                // Only show error if there's no fallback available
                VStack(spacing: 16) {
                    Image(systemSymbol: .exclamationmarkTriangle)
                        .font(.largeTitle)
                        .foregroundStyle(.white)
                    Text(errorMessage)
                        .foregroundStyle(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
            }
        }
        .overlay(alignment: .topTrailing) {
            if !isMuted, controlsVisible?.wrappedValue ?? true {
                CameraMuteButton(isMuted: isUserMuted) { isUserMuted.toggle() }
                    .padding(DesignSystem.Spaces.two)
                    .transition(.opacity)
            }
        }
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
        .task { await loadStream() }
        .onChange(of: isMuted) { _ in applyMute(to: player) }
        .onChange(of: isUserMuted) { _ in applyMute(to: player) }
        .onChange(of: player) { applyMute(to: $0) }
        .onChange(of: scenePhase) { recovery.sceneActiveChanged(to: $0 == .active, player: player) }
        .onDisappear { stopPlayback() }
    }

    /// Non-private for tests.
    @MainActor
    func stopPlayback() {
        recovery.stop()
        player?.pause()
        player = nil
        assetLoader = nil
    }

    @MainActor
    private func loadStream() async {
        guard let api = Current.api(for: server) else {
            handleError(L10n.CameraPlayer.Errors.unableToConnectToServer)
            return
        }

        do {
            let streamURL = try await fetchStreamURL(api: api)
            guard !Task.isCancelled else { return }
            await playStream(at: streamURL, api: api)
        } catch {
            guard !Task.isCancelled else { return }
            Current.Log.error("Failed to load HLS stream: \(error.localizedDescription)")
            handleError(error.localizedDescription)
        }
    }

    private func handleError(_ message: String) {
        if let onHLSUnsupported, !hasCalledFallback {
            hasCalledFallback = true
            onHLSUnsupported()
        } else {
            errorMessage = message
            isLoading = false
        }
    }

    /// Asks the server to start an HLS stream and resolves the playlist URL for it.
    ///
    /// `stream_camera` runs the same `camera.async_request_stream(..., "hls")` the frontend reaches
    /// through `camera/stream`, so a camera the frontend can play over HLS answers here too — but
    /// only once the request has actually completed, which is why this awaits the promise instead
    /// of reading whatever value it happens to hold.
    private func fetchStreamURL(api: HomeAssistantAPI) async throws -> URL {
        let response = try await api.StreamCamera(entityId: cameraEntityId).asyncValue()

        guard let hlsPath = response.hlsPath else {
            throw StreamError.noHLSAvailable
        }
        guard let baseURL = await api.server.activeURL() else {
            throw StreamError.noActiveURL
        }
        return Self.playlistURL(baseURL: baseURL, hlsPath: hlsPath)
    }

    /// Resolves the playlist against the server's URL. `hls_path` comes back server-absolute, so
    /// appending it with its leading slash intact leaves a double slash in the URL and swallows the
    /// base path of a server installed under a subpath.
    static func playlistURL(baseURL: URL, hlsPath: String) -> URL {
        CameraHLSStream.playlistURL(baseURL: baseURL, hlsPath: hlsPath)
    }

    /// Non-private for tests.
    @MainActor
    func applyMute(to avPlayer: AVPlayer?) {
        avPlayer?.isMuted = isMuted || isUserMuted
        // A Mac has no audio session: the player goes straight to the system output.
        #if !os(macOS)
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(
                .playback,
                mode: isMuted ? .moviePlayback : .default,
                options: isMuted ? .mixWithOthers : []
            )
        } catch {
            Current.Log.error("Failed to set audio session category: \(error.localizedDescription)")
        }
        #endif
    }

    /// Non-private for tests.
    @MainActor
    func handle(_ event: PlaybackEvent, of avPlayer: AVPlayer) {
        switch event {
        case .item(.readyToPlay):
            isLoading = false
            avPlayer.play()
        case .item(.failed):
            handleError(avPlayer.currentItem?.error?.localizedDescription ?? L10n.CameraPlayer.Errors.unknown)
        case let .timeControl(status):
            if status == .playing { onVideoStarted?() }
            recovery.timeControlChanged(to: status, of: avPlayer)
        default:
            break
        }
    }

    @MainActor
    private func playStream(at url: URL, api: HomeAssistantAPI) async {
        // A server behind a client certificate, or reached with a security exception, needs its
        // requests to go through the app's own session; AVFoundation cannot present either itself.
        let (asset, loader) = CameraHLSAssetLoader.asset(for: url, api: api)
        assetLoader = loader
        let playerItem = AVPlayerItem(asset: asset)
        let avPlayer = AVPlayer(playerItem: playerItem)
        applyMute(to: avPlayer)
        recovery.begin()
        player = avPlayer

        let events = playerItem.publisher(for: \.status).map(PlaybackEvent.item)
            .merge(with: avPlayer.publisher(for: \.timeControlStatus).map(PlaybackEvent.timeControl))
            .buffer(size: 8, prefetch: .keepFull, whenFull: .dropOldest)
        for await event in events.values {
            handle(event, of: avPlayer)
        }
    }

    enum PlaybackEvent {
        case item(AVPlayerItem.Status)
        case timeControl(AVPlayer.TimeControlStatus)
    }

    enum StreamError: LocalizedError {
        case noActiveURL
        case noHLSAvailable

        var errorDescription: String? {
            switch self {
            case .noActiveURL:
                return L10n.CameraPlayer.Errors.unableToConnectToServer
            case .noHLSAvailable:
                return L10n.CameraPlayer.Errors.noStreamAvailable
            }
        }
    }
}

#if DEBUG
#Preview {
    CameraStreamHLSView(
        server: ServerFixture.standard,
        cameraEntityId: "camera.front_door",
        cameraName: "Front Door"
    )
}
#endif
