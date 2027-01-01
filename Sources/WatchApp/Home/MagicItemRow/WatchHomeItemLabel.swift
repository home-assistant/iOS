import Shared
import SwiftUI

/// Shared layout for a watch home item row: an icon, a name with an optional subtitle, and an optional
/// trailing accessory (e.g. a chevron for folders). Looks like the tiles of the home dashboard
/// (`HADashboardWatchKit`), which are on the same screen.
///
/// The split variant (`onIconTap` + `onBodyTap`) renders the icon and the rest of the row as two
/// sibling plain buttons — SwiftUI doesn't support nesting a button inside another, so a split
/// row must not additionally be wrapped in its own `Button`. The body tap typically pushes a
/// screen through the `watchNavigate` environment action (buttons, not `NavigationLink` — see
/// `WatchNavigateAction`).
struct WatchHomeItemLabel<Icon: View, Accessory: View>: View {
    let name: String
    let subtitle: String?
    let textColor: Color
    let icon: Icon
    let accessory: Accessory
    let onIconTap: (() -> Void)?
    let onBodyTap: (() -> Void)?

    init(
        name: String,
        subtitle: String? = nil,
        textColor: Color,
        @ViewBuilder icon: () -> Icon,
        @ViewBuilder accessory: () -> Accessory = { EmptyView() },
        onIconTap: (() -> Void)? = nil,
        onBodyTap: (() -> Void)? = nil
    ) {
        self.name = name
        self.subtitle = subtitle
        self.textColor = textColor
        self.icon = icon()
        self.accessory = accessory()
        self.onIconTap = onIconTap
        self.onBodyTap = onBodyTap
    }

    var body: some View {
        HStack(spacing: DesignSystem.Spaces.one) {
            if let onIconTap, let onBodyTap {
                Button(action: onIconTap) {
                    icon
                }
                .watchHoldableButtonStyle()
                Button(action: onBodyTap) {
                    bodyContent
                }
                .watchHoldableButtonStyle()
            } else {
                icon
                bodyContent
            }
        }
        .padding(DesignSystem.Spaces.one)
        .frame(maxWidth: .infinity, minHeight: 52)
        .contentShape(Rectangle())
    }

    private var bodyContent: some View {
        HStack(spacing: DesignSystem.Spaces.one) {
            VStack(alignment: .leading, spacing: .zero) {
                Text(name)
                    .font(.system(.body, design: .rounded).weight(.medium))
                    .foregroundStyle(textColor)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                if let subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .multilineTextAlignment(.leading)
            accessory
        }
        .contentShape(Rectangle())
    }
}

extension View {
    /// The place of a watch home row's leading icon. Apply to the icon content (image or state view).
    ///
    /// - Parameter showsCircle: whether the icon is in a circle of its color, which tells one that does
    ///   something when it is tapped from one that only says what the row is.
    func watchRowIconContainer(color: UIColor, showsCircle: Bool = true) -> some View {
        frame(width: 36, height: 36)
            .background(Color(uiColor: color).opacity(showsCircle ? 0.25 : 0), in: Circle())
    }
}
