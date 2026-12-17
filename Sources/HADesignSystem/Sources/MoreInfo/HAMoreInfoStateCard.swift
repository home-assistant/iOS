#if !os(watchOS)
import HAIconic
import SwiftUI

/// The entity's own row at the top of a more-info dialog for a domain without a dedicated design:
/// icon, name, when it last changed, and the domain's control on the trailing edge. The SwiftUI
/// counterpart of the frontend's `state-card-content`, which `state-card-scene`,
/// `state-card-input_number`, `state-card-input_text` and `state-card-update` each fill.
///
/// The identity half is the frontend's `state-info`: a 40-point badge, then the name, both at
/// the body size. In a dialog the name sits over when the entity last changed; a row of a list,
/// such as a member of a group, has the name alone.
public struct HAMoreInfoStateCard<Trailing: View>: View {
    @Environment(\.locale) private var locale
    private let name: String
    private let icon: MaterialDesignIcons
    private let color: Color
    private let lastChanged: Date?
    private let now: Date
    private let trailing: Trailing

    public init(
        name: String,
        icon: MaterialDesignIcons,
        color: Color = .haPrimary,
        lastChanged: Date? = nil,
        now: Date = Date(),
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.name = name
        self.icon = icon
        self.color = color
        self.lastChanged = lastChanged
        self.now = now
        self.trailing = trailing()
    }

    private var lastChangedText: String? {
        guard let lastChanged else {
            return nil
        }
        return HARelativeTime.text(forChangeAt: lastChanged, relativeTo: now, locale: locale)
    }

    /// `state-badge`: a 24-point icon in a 40-point square.
    private static var badgeSize: CGFloat { 40 }

    public var body: some View {
        HStack(spacing: .zero) {
            HStack(spacing: DesignSystem.Spaces.one) {
                MaterialDesignIconsImage(icon: icon, size: 24)
                    .foregroundStyle(color)
                    .frame(width: Self.badgeSize, height: Self.badgeSize)
                VStack(alignment: .leading, spacing: .zero) {
                    Text(name)
                        .foregroundStyle(Color(uiColor: .label))
                    if let lastChangedText {
                        Text(lastChangedText)
                            .foregroundStyle(Color(uiColor: .secondaryLabel))
                    }
                }
                .lineLimit(1)
            }
            .accessibilityElement(children: .combine)
            // `.state { margin-inline-start: 16px }`
            Spacer(minLength: DesignSystem.Spaces.two)
            trailing
        }
        .font(.system(size: 14))
        .frame(minHeight: Self.badgeSize)
    }
}

#Preview {
    VStack {
        HAMoreInfoStateCard(
            name: "Romantic scene",
            icon: .paletteIcon,
            lastChanged: Date(timeIntervalSinceNow: -600),
            now: Date()
        ) {
            Button("Activate") {}
        }
        HAMoreInfoStateCard(name: "Kitchen lights", icon: .lightbulbIcon) {
            Toggle("", isOn: .constant(true)).labelsHidden().toggleStyle(.haEntitySwitch)
        }
        HAMoreInfoStateCard(
            name: "Box",
            icon: .rayVertexIcon,
            lastChanged: Date(timeIntervalSinceNow: -1200),
            now: Date()
        ) {
            Text("0 items")
        }
    }
    .padding()
}

extension HAMoreInfoStateCard: FrontendComponent {
    public static var frontendComponentName: String { "state-card-content" }
    public static var frontendComponentVersion: String { "2026-10-12" }
}

#endif
