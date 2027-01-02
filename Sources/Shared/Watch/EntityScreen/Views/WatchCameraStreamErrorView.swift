import SFSafeSymbols
import SwiftUI

/// What a camera's screen shows on the watch when no method could play the camera.
///
/// The error state of the camera notification on the iPhone (`NotificationErrorViewController`), in
/// the same words: what happened, a way to try again, and the reasons each method gave behind "Show
/// details", where they do not get in the way of someone who only wants to retry.
public struct WatchCameraStreamErrorView: View {
    let details: String
    let onRetry: () -> Void
    @State private var showsDetails: Bool

    /// - Parameters:
    ///   - details: what each method that was tried said; see `WatchCameraStream.failureDetails`.
    ///     Empty leaves the "Show details" row out.
    ///   - showsDetails: whether the details start out shown.
    public init(details: String, showsDetails: Bool = false, onRetry: @escaping () -> Void) {
        self.details = details
        self._showsDetails = State(initialValue: showsDetails)
        self.onRetry = onRetry
    }

    func toggleDetails() {
        showsDetails.toggle()
    }

    public var body: some View {
        GeometryReader { proxy in
            let scale = WatchEntityScreenView.scale(forWidth: proxy.size.width)
            // Scrolls, because with the details open it is taller than the screen.
            ScrollView {
                VStack(spacing: 6 * scale) {
                    Image(systemSymbol: .videoSlash)
                        .font(.system(size: 24 * scale))
                        .opacity(0.6)
                        .accessibilityHidden(true)
                    Text(verbatim: L10n.Extensions.NotificationContent.ErrorState.title)
                        .font(.system(size: 17 * scale, weight: .semibold))
                    Text(verbatim: L10n.Extensions.NotificationContent.ErrorState.message)
                        .font(.system(size: 13 * scale))
                        .opacity(0.6)
                    Button(action: onRetry) {
                        HStack(spacing: 6 * scale) {
                            Image(systemSymbol: .arrowClockwise)
                                .accessibilityHidden(true)
                            Text(verbatim: L10n.Extensions.NotificationContent.ErrorState.retry)
                        }
                        .font(.system(size: 16 * scale, weight: .semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .frame(maxWidth: .infinity)
                        .frame(height: 40 * scale)
                        .background(Color.white.opacity(0.18), in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 4 * scale)
                    if !details.isEmpty {
                        Button(action: toggleDetails) {
                            Text(
                                verbatim: showsDetails
                                    ? L10n.Extensions.NotificationContent.ErrorState.hideDetails
                                    : L10n.Extensions.NotificationContent.ErrorState.showDetails
                            )
                            .font(.system(size: 13 * scale))
                            .opacity(0.6)
                            .frame(maxWidth: .infinity)
                            .frame(height: 24 * scale)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        if showsDetails {
                            Text(verbatim: details)
                                .font(.system(size: 12 * scale))
                                .opacity(0.6)
                        }
                    }
                }
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12 * scale)
                // Clear of the close button and the clock above. A camera's screen has no bottom bar.
                .padding(.top, 40 * scale)
                .padding(.bottom, 12 * scale)
                .frame(maxWidth: .infinity, minHeight: proxy.size.height)
            }
        }
        .background(.black)
    }
}

#Preview {
    WatchCameraStreamErrorView(details: "HLS stream unavailable\n\nNo stream available", onRetry: {})
        .frame(width: 208, height: 248)
}
