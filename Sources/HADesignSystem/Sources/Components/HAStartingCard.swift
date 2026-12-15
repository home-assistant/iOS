#if !os(watchOS)
import SwiftUI

/// What a dashboard shows while Home Assistant is still starting: a spinner over a line of text.
/// The SwiftUI counterpart of the frontend's `hui-starting-card`.
public struct HAStartingCard: View {
    private let message: String

    /// - Parameter message: The frontend's "Home Assistant is starting, please wait…".
    public init(message: String) {
        self.message = message
    }

    public var body: some View {
        VStack(spacing: DesignSystem.Spaces.two) {
            ProgressView()
                .controlSize(.large)
            Text(message)
                .font(DesignSystem.Font.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(DesignSystem.Spaces.four)
    }
}

#Preview {
    HAStartingCard(message: "Home Assistant is starting, please wait…")
}

extension HAStartingCard: FrontendComponent {
    public static var frontendComponentName: String { "hui-starting-card" }
    public static var frontendComponentVersion: String { "2026-12-15" }
}
#endif
