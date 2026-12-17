import SwiftUI

/// What caused an entry of an entity's activity, beside its time: a person by their initials,
/// anything else by its icon. The frontend's `renderLogbookCauseIcon`.
struct DashboardLogbookCauseBadge: View {
    @EnvironmentObject private var context: DashboardContext

    let cause: LogbookCause

    /// `--cause-icon-size`.
    private static let size: CGFloat = 20

    var body: some View {
        Group {
            if cause.kind == .user {
                // `ha-user-badge`: the initials on the theme's light primary colour.
                Text(LogbookCause.initials(of: cause.name))
                    .font(.system(size: 9))
                    .foregroundStyle(FrontendColors.textLightPrimaryColor.color)
                    .frame(width: Self.size, height: Self.size)
                    .background(FrontendColors.lightPrimaryColor.color, in: Circle())
            } else {
                MaterialDesignIconsImage(icon: icon, size: Self.size)
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
            }
        }
        .accessibilityLabel(cause.name)
    }

    private var icon: MaterialDesignIcons {
        if let icon = cause.kind.icon {
            return icon
        }
        return cause.domain.flatMap(Domain.init(rawValue:)).map(context.describer.domainIcon) ?? .puzzleIcon
    }
}

#Preview {
    HStack {
        DashboardLogbookCauseBadge(cause: LogbookCause(kind: .user, name: "Bruno Pantaleão"))
        DashboardLogbookCauseBadge(cause: LogbookCause(kind: .automation, name: "Morning lights"))
        DashboardLogbookCauseBadge(cause: LogbookCause(kind: .integration, name: "Light", domain: "light"))
    }
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
