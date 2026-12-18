#if !os(watchOS)
import HAIconic
import SwiftUI

/// A row of a form that leads to a screen of its own: what it is about, a line that says more
/// and may run to several lines, and a chevron at its end. The `ha-md-list-item` of type
/// `button` the frontend's settings use between their fields.
///
/// Unlike ``HAListItemButton`` it has no padding at its sides: it sits in a form, in line with
/// the fields above and below it.
public struct HAListItemNavigation: View {
    private let headline: String
    private let supportingText: String?
    private let action: () -> Void

    public init(headline: String, supportingText: String? = nil, action: @escaping () -> Void) {
        self.headline = headline
        self.supportingText = supportingText
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: DesignSystem.Spaces.two) {
                HAListItemText(headline: headline, supportingText: supportingText, wrapsSupportingText: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                MaterialDesignIconsImage(icon: .chevronRightIcon, size: 24)
                    .foregroundStyle(Color(uiColor: .label))
            }
            .padding(.vertical, DesignSystem.Spaces.oneAndHalf)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    HAListItemNavigation(
        headline: "Voice assistants",
        supportingText: "Configure aliases and expose settings for voice assistants"
    ) {}
        .padding()
}

extension HAListItemNavigation: FrontendComponent {
    public static var frontendComponentName: String {
        "ha-md-list-item"
    }

    public static var frontendComponentVersion: String {
        "2026-12-18"
    }
}
#endif
