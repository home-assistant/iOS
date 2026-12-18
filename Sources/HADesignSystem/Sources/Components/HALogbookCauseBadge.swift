#if !os(watchOS)
import HAIconic
import SwiftUI

/// What caused an entry of an entity's activity, beside its time: a person by their initials on
/// the theme's light primary colour, anything else by its icon. The frontend's
/// `renderLogbookCauseIcon`, with its `ha-user-badge`.
public struct HALogbookCauseBadge: View {
    private let cause: HALogbookCause
    private let name: String

    /// `--cause-icon-size`.
    private static let size: CGFloat = 20

    /// - Parameter name: who or what it was, which is read out in place of the badge.
    public init(cause: HALogbookCause, name: String) {
        self.cause = cause
        self.name = name
    }

    public var body: some View {
        Group {
            switch cause {
            case let .user(initials):
                Text(initials)
                    .font(.system(size: 9))
                    .foregroundStyle(FrontendColors.textLightPrimaryColor.color)
                    .frame(width: Self.size, height: Self.size)
                    .background(FrontendColors.lightPrimaryColor.color, in: Circle())
            case let .icon(icon):
                MaterialDesignIconsImage(icon: icon, size: Self.size)
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
            }
        }
        .accessibilityLabel(name)
    }
}

#Preview {
    HStack {
        HALogbookCauseBadge(cause: .user(initials: "BP"), name: "Bruno Pantaleão")
        HALogbookCauseBadge(cause: .icon(.robotIcon), name: "Morning lights")
        HALogbookCauseBadge(cause: .icon(.lightbulbIcon), name: "Light")
    }
    .padding()
}

extension HALogbookCauseBadge: FrontendComponent {
    public static var frontendComponentName: String {
        "ha-logbook-renderer"
    }

    public static var frontendComponentVersion: String {
        "2026-11-25"
    }
}
#endif
