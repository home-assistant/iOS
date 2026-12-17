#if !os(watchOS)
import SwiftUI

/// What a row of a list says: a headline and, under it, an optional supporting line. The middle
/// column of the frontend's `ha-row-item`.
public struct HAListItemText: View {
    private let headline: String
    private let supportingText: String?
    private let wrapsSupportingText: Bool

    /// - Parameter wrapsSupportingText: Lets the supporting line run to as many lines as it
    ///   needs, where the frontend sets `wrap-supporting-text`.
    public init(headline: String, supportingText: String? = nil, wrapsSupportingText: Bool = false) {
        self.headline = headline
        self.supportingText = supportingText
        self.wrapsSupportingText = wrapsSupportingText
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: .zero) {
            Text(headline)
                .font(.system(size: 14))
                .foregroundStyle(Color(uiColor: .label))
                .lineLimit(1)
            if let supportingText, !supportingText.isEmpty {
                Text(supportingText)
                    // `--ha-font-size-s`.
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .lineLimit(wrapsSupportingText ? nil : 1)
                    .fixedSize(horizontal: false, vertical: wrapsSupportingText)
            }
        }
        .multilineTextAlignment(.leading)
    }
}

#Preview {
    VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
        HAListItemText(headline: "Voice assistants", supportingText: "Configure aliases and expose settings")
        HAListItemText(headline: "Enabled")
    }
    .padding()
}
#endif
