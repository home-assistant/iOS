import GRDB
import PromiseKit
import SFSafeSymbols
import Shared
import SwiftUI

/// A camera player view that plays a camera over the best streaming method it supports, falling
/// through to the next one when a stream can't be established.
///
/// The order comes from the camera's own `camera/capabilities`, the same way the frontend's
/// `ha-camera-stream` chooses its player; see `CameraStreamPlan`.
struct CameraPlayerView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    private let server: Server
    private let cameraName: String?
    /// Called when the picker switches to another camera, with the new entity id.
    private let onCameraChange: ((String) -> Void)?

    @State private var cameraEntityId: String
    /// The streaming methods to try for the current camera and which one is showing.
    @State private var playback = CameraPlayerPlayback()
    @State private var appEntity: HAAppEntity?
    @State private var name: String?
    @State private var subtitle: String?
    @State private var cameras: [HAAppEntity] = []
    /// Precomputed context subtitle per camera entity id, resolved once when the list is loaded so the
    /// picker rows don't hit the database on every render.
    @State private var cameraSubtitles: [String: String] = [:]
    /// Snapshot thumbnail per camera entity id, fetched lazily so the picker can show a live still with an
    /// SF Symbol placeholder until it arrives.
    @State private var cameraSnapshots: [String: UIImage] = [:]
    @State private var controlsVisible = true
    @State private var showLoader = true
    /// Whether the camera takes audio from the microphone, as reported by `camera/capabilities`.
    @State private var supportsTwoWayAudio = false

    private let controlSize: CGFloat = 44
    #if os(macOS)
    /// AppKit draws a menu item's image at the size it comes in, so the picker's stills are made as
    /// small as a menu row.
    private let snapshotThumbnailSize = CGSize(width: 32, height: 32)
    #else
    private let snapshotThumbnailSize = CGSize(width: 120, height: 120)
    #endif

    init(
        server: Server,
        cameraEntityId: String,
        cameraName: String? = nil,
        onCameraChange: ((String) -> Void)? = nil
    ) {
        self.server = server
        self._cameraEntityId = State(initialValue: cameraEntityId)
        self.cameraName = cameraName
        self.onCameraChange = onCameraChange
    }

    var body: some View {
        ZStack {
            content

            if playback.isLoaderVisible(webRTCIsLoading: showLoader) {
                CameraStreamLoadingView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black.ignoresSafeArea())
        // The stream takes the whole screen and the controls float over it, each on its own glass
        // (or material before iOS 26), so nothing needs a scrim to stay legible. The WebRTC player
        // adds mute and the microphone the same way, see `WebRTCVideoPlayerControlsView`.
        .overlay(alignment: .topLeading) {
            if controlsVisible {
                HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemSymbol: .xmark)
                            .font(DesignSystem.Font.body.weight(.semibold))
                            .foregroundStyle(.primary)
                            .frame(width: controlSize, height: controlSize)
                            .haGlassBackground(in: Circle())
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(L10n.closeLabel)

                    nameBadge

                    Spacer(minLength: DesignSystem.Spaces.oneAndHalf)

                    // Kiosks are mostly iPads on a wall, where the time is worth having on screen
                    // with the status bar hidden. A phone's top row has no room to spare for it.
                    if horizontalSizeClass == .regular {
                        TimelineView(.everyMinute) { _ in
                            Text(Current.date(), format: .dateTime.hour().minute())
                                .font(DesignSystem.Font.subheadline.weight(.semibold))
                                .monospacedDigit()
                                .foregroundStyle(.primary)
                                .padding(.horizontal, DesignSystem.Spaces.two)
                                .frame(height: controlSize)
                                .haGlassBackground(in: Capsule(), isInteractive: false)
                        }
                        .allowsHitTesting(false)
                    }
                }
                .padding(DesignSystem.Spaces.two)
                // The WebRTC player, and the HLS one once it plays on its own, put a mute button in the
                // trailing corner, at the same inset and size, so the clock and a long name stop short of it.
                .padding(.trailing, playback.hasMuteButton ? controlSize + DesignSystem.Spaces.oneAndHalf : .zero)
                .transition(.opacity)
            }
        }
        .overlay(alignment: .bottomLeading) {
            if let visible = playback.visible, Current.settingsStore.showCameraStreamTypeBadge {
                CameraStreamTypeBadge(playerType: visible)
                    .padding(DesignSystem.Spaces.two)
            }
        }
        // The WebRTC and HLS players toggle `controlsVisible` inside `withAnimation`; the MJPEG one
        // toggles it bare, so the fade is scoped here for every player type.
        .animation(.easeInOut(duration: 0.2), value: controlsVisible)
        .onAppear {
            loadMetadata()
            loadCameras()
        }
        // Tied to the view's lifecycle rather than launched loose from `onAppear`, so the fetch is
        // cancelled on dismissal and reruns by itself when the picker switches camera.
        .task(id: cameraEntityId) {
            await loadCapabilities()
        }
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
        .preferredColorScheme(.dark)
    }

    /// Entities can reach the picker without a usable name — an empty `friendly_name` upstream, or no
    /// cached entity at all — and a menu row with no title is unpickable, so fall back to a generic
    /// localized "Camera" rather than rendering blank.
    private func displayName(_ name: String?) -> String {
        guard let name, !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return L10n.CameraPlayer.defaultCameraName
        }
        return name
    }

    /// The camera name and area on a glass capsule, which opens the camera picker when there is
    /// another camera to switch to.
    @ViewBuilder
    private var nameBadge: some View {
        if cameras.count > 1 {
            Menu {
                Group {
                    ForEach(cameras) { camera in
                        Button {
                            switchCamera(to: camera.entityId)
                        } label: {
                            if let snapshot = cameraSnapshots[camera.entityId] {
                                Image(uiImage: snapshot)
                                    .renderingMode(.original)
                                    .clipShape(RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.one))
                            } else {
                                Image(systemSymbol: .videoFill)
                            }
                            Text(displayName(camera.name))
                            if let subtitle = cameraSubtitles[camera.entityId], !subtitle.isEmpty {
                                Text(subtitle)
                            }
                        }
                    }
                }
                .onAppear {
                    Task { await loadSnapshots(for: cameras) }
                }
            } label: {
                nameBadgeLabel
            }
            .menuOrder(.fixed)
            .buttonStyle(.plain)
        } else {
            nameBadgeLabel
        }
    }

    private var nameBadgeLabel: some View {
        HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
            VStack(alignment: .leading, spacing: .zero) {
                Text(displayName(name))
                    .font(DesignSystem.Font.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                if let subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(DesignSystem.Font.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .lineLimit(1)
            .truncationMode(.middle)
            if cameras.count > 1 {
                Image(systemSymbol: .chevronUpChevronDown)
                    .font(DesignSystem.Font.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.leading, DesignSystem.Spaces.two + DesignSystem.Spaces.half)
        .padding(.trailing, DesignSystem.Spaces.two)
        .frame(minHeight: controlSize)
        .haGlassBackground(in: Capsule())
        .contentShape(Capsule())
    }

    private var content: some View {
        ZStack {
            // Waiting on `camera/capabilities` to say which player this camera needs; the
            // loader in `body` covers this.
            Color.black
            ForEach(playback.mounted, id: \.self) { playerType in
                player(playerType)
                    .opacity(playback.visible == playerType ? 1 : 0)
                    .allowsHitTesting(playback.visible == playerType)
                    .accessibilityHidden(playback.visible != playerType)
            }
        }
        // Rebuild the whole player subtree when the camera changes so the previous stream is torn
        // down cleanly (the WebRTC controller closes its connection in `viewWillDisappear`) before a
        // new one starts, rather than reusing the existing player/view model.
        .id(cameraEntityId)
    }

    @ViewBuilder
    private func player(_ playerType: CameraPlayerType) -> some View {
        switch playerType {
        case .webRTC:
            WebRTCVideoPlayerView(
                server: server,
                cameraEntityId: cameraEntityId,
                cameraName: name ?? cameraName,
                supportsTalkback: supportsTwoWayAudio,
                hasStandIn: playback.visible == .hls,
                controlsVisible: $controlsVisible,
                showLoader: $showLoader,
                onWebRTCUnsupported: {
                    advanceToNextPlayer(from: .webRTC)
                },
                onVideoStarted: { withAnimation { playback.videoStarted(on: .webRTC) } }
            )
        case .hls:
            CameraStreamHLSView(
                server: server,
                cameraEntityId: cameraEntityId,
                cameraName: name ?? cameraName,
                controlsVisible: $controlsVisible,
                isMuted: playback.isRacingHLS,
                onHLSUnsupported: {
                    advanceToNextPlayer(from: .hls)
                },
                onVideoStarted: { withAnimation { playback.videoStarted(on: .hls) } }
            )
        case .mjpeg:
            CameraMJPEGPlayerView(
                server: server,
                cameraEntityId: cameraEntityId,
                cameraName: name ?? cameraName,
                controlsVisible: $controlsVisible
            )
        }
    }

    /// Moves to the next streaming method after `player` failed.
    private func advanceToNextPlayer(from player: CameraPlayerType) {
        var advanced = playback
        guard let next = advanced.advance(from: player) else { return }
        Current.Log.info("Camera \(cameraEntityId) could not stream over \(player), falling back to \(next)")
        showLoader = true
        withAnimation {
            playback = advanced
        }
    }

    /// Asks the server which stream types this camera supports and builds the fallback order from
    /// it, exactly as the frontend does before it mounts a player.
    @MainActor
    private func loadCapabilities() async {
        let entityId = cameraEntityId
        let outcome = await CameraCapabilities.fetch(server: server, cameraEntityId: entityId)
        // Cancelling the task does not stop the request already in flight, so a switch of camera
        // mid-fetch still lands here; a stale answer must not decide the plan for the camera now
        // on screen.
        guard entityId == cameraEntityId else { return }
        // Core only reports two-way audio for a camera it can stream over WebRTC with the Labs
        // preview switched on, so nothing else needs checking here. Catalyst has no microphone
        // stream, as the frontend is told through `hasCameraMicrophoneStream`.
        supportsTwoWayAudio = (outcome.capabilities?.twoWayAudio ?? false) && !Current.isMac
        playback.start(with: CameraStreamPlan.players(for: outcome))
    }

    private func loadMetadata() {
        appEntity = HAAppEntity.entity(id: cameraEntityId, serverId: server.identifier.rawValue)
        name = appEntity?.name ?? cameraName
        subtitle = appEntity?.contextualSubtitle
    }

    private func loadCameras() {
        do {
            let loaded = try HAAppEntity.config()
                .filter { $0.serverId == server.identifier.rawValue && $0.domain == Domain.camera.rawValue }
                .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
            cameras = loaded
            cameraSubtitles = Dictionary(
                uniqueKeysWithValues: loaded.compactMap { camera in
                    camera.contextualSubtitle.map { (camera.entityId, $0) }
                }
            )
            cameraSnapshots = Dictionary(
                uniqueKeysWithValues: loaded.compactMap { camera in
                    CameraPickerSnapshotCache.shared.image(for: snapshotKey(for: camera)).map { (camera.entityId, $0) }
                }
            )
        } catch {
            Current.Log.error("Failed to load cameras for picker: \(error)")
        }
    }

    private func snapshotKey(for camera: HAAppEntity) -> CameraPickerSnapshotCache.Key {
        CameraPickerSnapshotCache.Key(serverId: server.identifier.rawValue, entityId: camera.entityId)
    }

    /// Fetches a still thumbnail for each camera to show as its picker icon, once the picker is
    /// actually opened. Failures leave that camera on its SF Symbol placeholder and are remembered,
    /// so a camera the server cannot produce an image for is not asked again on every open.
    @MainActor
    private func loadSnapshots(for cameras: [HAAppEntity]) async {
        guard let api = Current.api(for: server) else { return }
        let cache = CameraPickerSnapshotCache.shared
        for camera in cameras where cameraSnapshots[camera.entityId] == nil {
            let key = snapshotKey(for: camera)
            guard cache.shouldFetch(key) else { continue }
            do {
                let image = try await api.getCameraSnapshot(cameraEntityID: camera.entityId).asyncValue()
                let thumbnail = await makeThumbnail(of: image)
                cache.store(thumbnail, for: key)
                cameraSnapshots[camera.entityId] = thumbnail
            } catch {
                cache.recordFailure(for: key)
                Current.Log.error("Failed to load snapshot for \(camera.entityId): \(error)")
            }
        }
    }

    private func makeThumbnail(of image: UIImage) async -> UIImage {
        #if os(macOS)
        let scale = min(
            snapshotThumbnailSize.width / image.size.width,
            snapshotThumbnailSize.height / image.size.height
        )
        guard scale.isFinite, scale < 1 else { return image }
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        return UIGraphicsImageRenderer(size: size).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
        #else
        return await image.byPreparingThumbnail(ofSize: snapshotThumbnailSize) ?? image
        #endif
    }

    /// Non-private for tests.
    func switchCamera(to entityId: String) {
        guard entityId != cameraEntityId else { return }
        // Show the loader while the new camera's capabilities are fetched and its stream connects.
        // Changing `cameraEntityId` re-identifies `content`, tearing down the current player first.
        showLoader = true
        playback.clear()
        supportsTwoWayAudio = false
        cameraEntityId = entityId
        loadMetadata()
        onCameraChange?(entityId)
    }
}

#if DEBUG
#Preview {
    CameraPlayerView(
        server: ServerFixture.standard,
        cameraEntityId: "camera.front_door",
        cameraName: "Front Door"
    )
}
#endif
