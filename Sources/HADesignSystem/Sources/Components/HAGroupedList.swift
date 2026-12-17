#if !os(watchOS)
import SwiftUI

/// An optional header over a framed box of rows separated by hairlines: the grouped list of the
/// frontend's settings and detail views. The SwiftUI counterpart of `ha-grouped-list`.
///
/// Its rows are ``HAListItemValue`` for a fact and ``HAListItemButton`` for a row that leads
/// somewhere. The hairlines are the list's own colour showing between the rows, which is why a
/// row paints its own background.
public struct HAGroupedList<Content: View>: View {
    private let header: String?
    private let content: Content

    public init(header: String? = nil, @ViewBuilder content: () -> Content) {
        self.header = header
        self.content = content()
    }

    /// `--ha-row-item-padding-inline` inside a grouped list: `--ha-space-3`.
    static var rowPadding: CGFloat { DesignSystem.Spaces.oneAndHalf }
    private static var borderWidth: CGFloat { 1 }

    public var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
            if let header {
                Text(header)
                    // `--ha-font-size-m` at medium weight, in the secondary colour.
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.secondary)
                    // In line with the rows' text: their padding and the frame's border.
                    .padding(.leading, Self.rowPadding + Self.borderWidth)
                    .accessibilityAddTraits(.isHeader)
            }
            VStack(spacing: Self.borderWidth) {
                content
            }
            .background(Color.haDivider)
            .clipShape(RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.oneAndHalf))
            .overlay {
                RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.oneAndHalf)
                    .strokeBorder(Color.haDivider, lineWidth: Self.borderWidth)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.three) {
        HAGroupedList(header: "Entity") {
            HAListItemValue(label: "State", value: "On")
            HAListItemValue(label: "Last changed", value: "December 17, 2026 at 3:09:28 PM")
        }
        HAGroupedList(header: "Automations") {
            HAListItemButton(headline: "Create as a new trigger", icon: .robotOutlineIcon, endIcon: .plusIcon) {}
            HAListItemButton(headline: "Create as a new condition", icon: .playlistCheckIcon, endIcon: .plusIcon) {}
        }
    }
    .padding()
    .background(Color.haCardBackground)
}

extension HAGroupedList: FrontendComponent {
    public static var frontendComponentName: String { "ha-grouped-list" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
