#if !os(watchOS)
import HAIconic
import SwiftUI

/// The message of a view with nothing in it: an icon, a title, a line or two and the buttons
/// that do something about it, centred. The SwiftUI counterpart of the frontend's
/// `hui-empty-state-card`.
///
/// ``HAEmptyStateView`` is the frontend's `ha-empty-state`, which fills a page; this is the card
/// a dashboard puts among its other cards.
public struct HAEmptyStateCard<Actions: View>: View {
    private let icon: MaterialDesignIcons?
    private let title: String?
    private let content: String?
    private let actions: Actions
    private let hasActions: Bool

    /// `--mdc-icon-size: var(--ha-space-16)`.
    private static var iconSize: CGFloat { 64 }
    /// `max-width: 640px` of the card's content.
    private static var maxWidth: CGFloat { 640 }

    public init(
        icon: MaterialDesignIcons? = nil,
        title: String? = nil,
        content: String? = nil,
        @ViewBuilder actions: () -> Actions
    ) {
        self.icon = icon
        self.title = title
        self.content = content
        self.actions = actions()
        self.hasActions = Actions.self != EmptyView.self
    }

    public var body: some View {
        VStack(spacing: DesignSystem.Spaces.two) {
            if let icon {
                MaterialDesignIconsImage(icon: icon, size: Self.iconSize)
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
                    .accessibilityHidden(true)
            }
            if let title {
                // `--ha-font-size-xl` at weight 500.
                Text(title)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(Color(uiColor: .label))
                    .accessibilityAddTraits(.isHeader)
            }
            if let content {
                Text(content)
                    .font(.system(size: 14))
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
            }
            if hasActions {
                FlowLayout(spacing: DesignSystem.Spaces.one, centersRows: true) {
                    actions
                }
            }
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: Self.maxWidth)
        .padding(.vertical, DesignSystem.Spaces.four)
        .padding(.horizontal, DesignSystem.Spaces.two)
        .frame(maxWidth: .infinity)
    }
}

public extension HAEmptyStateCard where Actions == EmptyView {
    /// A message with nothing to do about it.
    init(icon: MaterialDesignIcons? = nil, title: String? = nil, content: String? = nil) {
        self.init(icon: icon, title: title, content: content) { EmptyView() }
    }
}

#Preview {
    HAEmptyStateCard(
        icon: .sofaIcon,
        title: "Nothing here yet",
        content: "Add devices to this area to see them here."
    ) {
        Button("Add device") {}
            .buttonStyle(.primaryButton)
        Button("Learn more") {}
            .buttonStyle(.secondaryButton)
    }
}

extension HAEmptyStateCard: FrontendComponent {
    public static var frontendComponentName: String { "hui-empty-state-card" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
