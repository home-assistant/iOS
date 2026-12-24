import Shared
import SwiftUI

/// A camera on the whole screen, playing.
struct TVCameraView: View {
    @StateObject private var model: TVCameraModel
    /// Whether HLS has nothing to show right now: at first, and when the stream falls behind.
    @State private var isWaiting = true
    private let entity: DashboardEntityObservable
    private let name: String
    private let theme: ResolvedTheme

    init(entity: DashboardEntityObservable, name: String, server: Server, theme: ResolvedTheme) {
        self.entity = entity
        self.name = name
        self.theme = theme
        self._model = .init(wrappedValue: TVCameraModel(server: server, entityId: entity.entityId))
    }

    var body: some View {
        Group {
            switch model.state {
            case .connecting:
                ProgressView(name)
            case let .webRTC(peer):
                TVCameraVideoView(peer: peer)
                    // A stream that was lost comes back as another one, for which the view is made anew.
                    .id(ObjectIdentifier(peer))
                    .ignoresSafeArea()
                    .accessibilityLabel(name)
            case let .hls(player):
                TVCameraPlayerView(player: player)
                    .ignoresSafeArea()
                    .overlay {
                        if isWaiting {
                            ProgressView()
                        }
                    }
                    .onReceive(player.publisher(for: \.timeControlStatus).receive(on: DispatchQueue.main)) {
                        isWaiting = $0 != .playing
                    }
                    .accessibilityLabel(name)
            case .picturesOnly:
                TVEntityDetailsView(entity: entity, theme: theme)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black.ignoresSafeArea())
        .task {
            await model.run()
        }
        // The screen saver knows of films, not of these.
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }
}
