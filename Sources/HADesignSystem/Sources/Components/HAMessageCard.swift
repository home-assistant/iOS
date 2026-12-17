#if !os(watchOS)
import SwiftUI

/// A card that only says something: a header and a paragraph under it. What the frontend's
/// `hui-recovery-mode-card` is.
public struct HAMessageCard: View {
    private let header: String
    private let message: String

    public init(header: String, message: String) {
        self.header = header
        self.message = message
    }

    public var body: some View {
        HACard(header: header) {
            Text(message)
                .font(DesignSystem.Font.body)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding([.horizontal, .bottom], DesignSystem.Spaces.two)
        }
    }
}

#Preview {
    HAMessageCard(
        header: "Recovery mode",
        message: "Home Assistant ran into trouble while loading your configuration and is now running in recovery mode."
    )
    .padding()
}

extension HAMessageCard: FrontendComponent {
    public static var frontendComponentName: String { "hui-recovery-mode-card" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
