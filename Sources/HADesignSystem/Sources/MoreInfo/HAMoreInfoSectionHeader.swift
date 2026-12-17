#if !os(watchOS)
import SwiftUI

/// The title of a section of an entity's details, with a link to the whole of what the section
/// shows a part of. The SwiftUI counterpart of the `.header` that `ha-more-info-history` and
/// `ha-more-info-logbook` share: an `h2` and a "Show more" link.
public struct HAMoreInfoSectionHeader: View {
    private let title: String
    private let subtitle: String?
    private let linkTitle: String?
    private let onOpenLink: (() -> Void)?

    /// - Parameters:
    ///   - subtitle: A note under the title, such as how a chart's readings were aggregated.
    ///   - linkTitle: What the link says. Left out, or without `onOpenLink`, there is no link.
    public init(
        title: String,
        subtitle: String? = nil,
        linkTitle: String? = nil,
        onOpenLink: (() -> Void)? = nil
    ) {
        self.title = title
        self.subtitle = subtitle
        self.linkTitle = linkTitle
        self.onOpenLink = onOpenLink
    }

    public var body: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: .zero) {
                // `h2`: `--ha-font-size-xl` at `--ha-font-weight-medium`.
                Text(title)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(Color(uiColor: .label))
                    .lineLimit(1)
                    // `line-height: var(--ha-line-height-normal)`: one and a half times the size.
                    .frame(minHeight: 30)
                    .accessibilityAddTraits(.isHeader)
                if let subtitle {
                    Text(subtitle)
                        .font(.system(size: 12))
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                }
            }
            Spacer(minLength: DesignSystem.Spaces.one)
            if let linkTitle, let onOpenLink {
                Button(action: onOpenLink) {
                    Text(linkTitle)
                        .font(.system(size: 14))
                        .underline()
                        .foregroundStyle(Color.haPrimary)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.three) {
        HAMoreInfoSectionHeader(title: "History", linkTitle: "Show more") {}
        HAMoreInfoSectionHeader(title: "History", subtitle: "5-minute aggregated", linkTitle: "Show more") {}
        HAMoreInfoSectionHeader(title: "Activity")
    }
    .padding()
}

extension HAMoreInfoSectionHeader: FrontendComponent {
    public static var frontendComponentName: String { "ha-more-info-history" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
