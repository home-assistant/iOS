#if !os(watchOS)
import SwiftUI

/// A line that says something is under way, with a small spinner before its words: "Showing
/// what was saved. Connecting…".
public struct HAStatusLine: View {
    private let text: String

    public init(_ text: String) {
        self.text = text
    }

    public var body: some View {
        HStack(spacing: DesignSystem.Spaces.one) {
            ProgressView()
                .controlSize(.small)
            Text(text)
                .font(DesignSystem.Font.footnote)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    HAStatusLine("Showing what was saved. Connecting…")
        .padding()
}
#endif
