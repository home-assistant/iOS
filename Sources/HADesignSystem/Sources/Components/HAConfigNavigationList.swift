#if !os(watchOS)
import HAIconic
import SwiftUI

/// A list of settings pages, each a row that leads to its page: a white icon on a disc of the
/// page's colour, its name and a line about it. The SwiftUI counterpart of the frontend's
/// `ha-config-navigation-list`.
///
/// A phone's rows have no chevron, as the frontend's have none when it is narrow.
public struct HAConfigNavigationList: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    private let items: [HAConfigNavigationItem]
    private let onSelect: (HAConfigNavigationItem) -> Void

    /// `ha-svg-icon { width: 24px; height: 24px; padding: 8px }`.
    private static var iconSize: CGFloat { 24 }
    private static var discSize: CGFloat { 40 }

    public init(items: [HAConfigNavigationItem], onSelect: @escaping (HAConfigNavigationItem) -> Void) {
        self.items = items
        self.onSelect = onSelect
    }

    public var body: some View {
        VStack(spacing: .zero) {
            ForEach(items) { item in
                HAListItemButton {
                    onSelect(item)
                } content: {
                    HAListItemText(headline: item.title, supportingText: item.description)
                } start: {
                    MaterialDesignIconsImage(icon: item.icon, size: Self.iconSize)
                        .foregroundStyle(item.iconColor == nil ? Color(uiColor: .secondaryLabel) : Color.white)
                        .frame(width: Self.discSize, height: Self.discSize)
                        .background(item.iconColor ?? .clear, in: Circle())
                        .accessibilityHidden(true)
                } end: {
                    if horizontalSizeClass == .regular {
                        HAListItemIcon(icon: .chevronRightIcon)
                    }
                }
            }
        }
    }
}

#Preview {
    HAConfigNavigationList(items: [
        HAConfigNavigationItem(
            id: "devices",
            title: "Devices & services",
            description: "Integrations, devices, entities, and helpers",
            icon: .devicesIcon,
            iconColor: Color(hex: "#0D47A1")
        ),
        HAConfigNavigationItem(
            id: "automations",
            title: "Automations & scenes",
            description: "Automations, scenes, scripts, and blueprints",
            icon: .robotIcon,
            iconColor: Color(hex: "#518C43")
        ),
        HAConfigNavigationItem(id: "plain", title: "No disc and no line", icon: .cogIcon),
    ]) { _ in }
}

extension HAConfigNavigationList: FrontendComponent {
    public static var frontendComponentName: String { "ha-config-navigation-list" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
