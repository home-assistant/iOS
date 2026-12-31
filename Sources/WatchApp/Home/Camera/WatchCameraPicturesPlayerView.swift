import Shared
import SwiftUI
import WatchKit

/// A camera's pictures on the watch, drawn over the picture of the camera's screen.
struct WatchCameraPicturesPlayerView: View {
    @StateObject private var model: WatchCameraPicturesPlayerModel
    private let fills: Bool
    private let earlierFailures: [Error]
    private let onRetry: () -> Void

    /// - Parameters:
    ///   - fills: whether the picture covers the screen, as the one under it does, or shows whole.
    ///   - earlierFailures: what went wrong with the methods tried before this one, for the error
    ///     screen to list when this last one fails too.
    ///   - onRetry: starts the camera over from its most preferred method.
    init(
        server: Server,
        cameraEntityId: String,
        fills: Bool,
        earlierFailures: [Error] = [],
        onRetry: @escaping () -> Void
    ) {
        self._model = .init(wrappedValue: WatchCameraPicturesPlayerModel(
            server: server,
            cameraEntityId: cameraEntityId
        ))
        self.fills = fills
        self.earlierFailures = earlierFailures
        self.onRetry = onRetry
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                if let image = model.image {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: fills ? .fill : .fit)
                        .frame(width: proxy.size.width, height: proxy.size.height)
                        .background(.black)
                        .clipped()
                        .accessibilityHidden(true)
                }
                if model.isLoading {
                    WatchCameraLoadingView()
                }
                if let error = model.error {
                    WatchCameraStreamErrorView(
                        details: WatchCameraStream.failureDetails(earlierFailures + [error]),
                        onRetry: onRetry
                    )
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .onAppear {
                model.size = pictureSize(in: proxy.size, fills: fills)
                model.start()
            }
            // The new value, as handed over: the view this closure was made for still has the old one.
            .onChange(of: fills) { fills in
                model.size = pictureSize(in: proxy.size, fills: fills)
            }
        }
        .onDisappear { model.stop() }
    }

    /// The pictures are asked for no larger than they are drawn.
    private func pictureSize(in bounds: CGSize, fills: Bool) -> CGSize {
        WatchCameraStream.pictureSize(in: bounds, scale: WKInterfaceDevice.current().screenScale, fills: fills)
    }
}

#Preview {
    WatchCameraPicturesPlayerView(
        server: ServerFixture.standard,
        cameraEntityId: "camera.front_door",
        fills: true,
        onRetry: {}
    )
}
