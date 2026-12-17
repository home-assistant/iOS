#if !os(watchOS)
import HAIconic
import SwiftUI

/// What a framed web page says when it could not be loaded: small enough for the frame of a
/// card, centred in whatever room the frame has.
public struct HAWebFrameError: View {
    private let title: String
    private let message: String
    private let retryTitle: String?
    private let onRetry: () -> Void

    /// - Parameter retryTitle: the button that tries again. `nil` where trying again would
    ///   change nothing, as for an address that cannot be shown at all.
    public init(title: String, message: String, retryTitle: String? = nil, onRetry: @escaping () -> Void = {}) {
        self.title = title
        self.message = message
        self.retryTitle = retryTitle
        self.onRetry = onRetry
    }

    public var body: some View {
        VStack(spacing: DesignSystem.Spaces.one) {
            MaterialDesignIconsImage(icon: .webOffIcon, size: 32)
                .foregroundStyle(Color(uiColor: .secondaryLabel))
                .accessibilityHidden(true)
            Text(title)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(Color(uiColor: .label))
            Text(message)
                .font(.system(size: 14))
                .foregroundStyle(Color(uiColor: .secondaryLabel))
                .fixedSize(horizontal: false, vertical: true)
            if let retryTitle {
                Button(retryTitle, action: onRetry)
                    .buttonStyle(.haCompact(.brand, appearance: .plain))
            }
        }
        .multilineTextAlignment(.center)
        .padding(DesignSystem.Spaces.two)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    HAWebFrameError(
        title: "This page could not be loaded",
        message: "The server could not be reached.",
        retryTitle: "Try again"
    )
    .frame(height: 220)
}
#endif
