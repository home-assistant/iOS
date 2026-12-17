#if !os(watchOS)
import HAIconic
import SwiftUI

/// A row that leads somewhere or does something: a headline, an optional line under it, an
/// optional icon ahead of them and one after. The SwiftUI counterpart of the frontend's
/// `ha-list-item-button`.
public struct HAListItemButton<Content: View, Start: View, End: View>: View {
    private let isDisabled: Bool
    private let isCompact: Bool
    private let action: () -> Void
    private let content: Content
    private let start: Start
    private let end: End

    /// - Parameters:
    ///   - isCompact: The 40pt row of a list of facts, where a row that copies or links sits
    ///     among ``HAListItemValue`` rows; the frontend's views set it with `--ha-row-item-min-height`.
    ///   - content: What the row says, in place of a headline and a supporting text.
    ///   - start: What leads the row, usually an icon.
    ///   - end: What ends it: a chevron, a plus, a copy glyph.
    public init(
        isDisabled: Bool = false,
        isCompact: Bool = false,
        action: @escaping () -> Void,
        @ViewBuilder content: () -> Content,
        @ViewBuilder start: () -> Start,
        @ViewBuilder end: () -> End
    ) {
        self.isDisabled = isDisabled
        self.isCompact = isCompact
        self.action = action
        self.content = content()
        self.start = start()
        self.end = end()
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: isCompact ? DesignSystem.Spaces.oneAndHalf : DesignSystem.Spaces.two) {
                start
                    .foregroundStyle(Color(uiColor: .label).opacity(0.75))
                content
                    .frame(maxWidth: .infinity, alignment: .leading)
                end
                    .foregroundStyle(Color(uiColor: .label).opacity(0.75))
            }
            .font(.system(size: 14))
            .foregroundStyle(Color(uiColor: .label))
            .padding(.vertical, isCompact ? DesignSystem.Spaces.one : DesignSystem.Spaces.oneAndHalf)
            .padding(.horizontal, HAGroupedList<EmptyView>.rowPadding)
            .frame(maxWidth: .infinity, minHeight: isCompact ? HAListItemValue<Text>.minHeight : 48)
            .background(Color.haCardBackground)
            .contentShape(Rectangle())
        }
        .buttonStyle(HAListItemButtonStyle())
        .disabled(isDisabled)
        .opacity(isDisabled ? 0.5 : 1)
    }
}

public extension HAListItemButton where Content == HAListItemText, Start == HAListItemIcon, End == HAListItemIcon {
    /// A row with a headline, with an icon either side of it when it has them.
    init(
        headline: String,
        supportingText: String? = nil,
        icon: MaterialDesignIcons? = nil,
        endIcon: MaterialDesignIcons? = .chevronRightIcon,
        isDisabled: Bool = false,
        action: @escaping () -> Void
    ) {
        self.init(isDisabled: isDisabled, action: action) {
            HAListItemText(headline: headline, supportingText: supportingText)
        } start: {
            HAListItemIcon(icon: icon)
        } end: {
            HAListItemIcon(icon: endIcon)
        }
    }
}

public extension HAListItemButton where Content == HAListItemLink, Start == EmptyView, End == HAListItemIcon {
    /// A fact that is also a way somewhere, or that can be copied: its label, its value and the
    /// glyph of what a tap does. The `link-row` of the frontend's detail views.
    init(
        label: String,
        value: String,
        valueIcon: MaterialDesignIcons? = nil,
        endIcon: MaterialDesignIcons? = .chevronRightIcon,
        action: @escaping () -> Void
    ) {
        self.init(isCompact: true, action: action) {
            HAListItemLink(label: label, value: value, valueIcon: valueIcon)
        } start: {
            EmptyView()
        } end: {
            HAListItemIcon(icon: endIcon, size: 20)
        }
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.three) {
        HAGroupedList(header: "App actions") {
            HAListItemButton(headline: "CarPlay", icon: .carIcon, endIcon: .plusIcon) {}
            HAListItemButton(
                headline: "Apple Watch",
                supportingText: "Pair a watch first",
                icon: .watchIcon,
                endIcon: .plusIcon,
                isDisabled: true
            ) {}
        }
        HAGroupedList(header: "Context") {
            HAListItemButton(label: "Area", value: "Kitchen", valueIcon: .sofaIcon) {}
            HAListItemButton(label: "ID", value: "light.kitchen_lights", endIcon: .contentCopyIcon) {}
        }
    }
    .padding()
    .background(Color.haCardBackground)
}

extension HAListItemButton: FrontendComponent {
    public static var frontendComponentName: String { "ha-list-item-button" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
