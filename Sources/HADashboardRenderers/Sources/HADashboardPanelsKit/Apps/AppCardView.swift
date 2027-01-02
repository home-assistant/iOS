import HADashboardUIKit
import SwiftUI

/// An installed app in the list: its icon, name and description, and under them what it is doing
/// and what there is to know of it (`supervisor-apps-card-content`).
struct AppCardView<Host: DashboardAppsHost>: View {
    @Environment(\.haRadii) private var radii
    @Environment(\.dashboardAppsStrings) private var strings
    @ObservedObject var host: Host
    let app: SupervisorApp
    var operation: AppOperation?
    /// Whether the card is one of the store's: it then says that the app is installed rather than
    /// what it is doing, and that it has an update only when it is.
    var isStoreListing = false
    let action: () -> Void

    private var showsUpdate: Bool {
        app.isUpdateAvailable && (!isStoreListing || app.isInstalledInStore)
    }

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.oneAndHalf) {
                HStack(alignment: .top, spacing: DesignSystem.Spaces.two) {
                    AppIconView(host: host, app: app)
                    VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                        Text(app.displayName)
                            .haFont(.system(size: 16, weight: .medium))
                            .haTextStyle(.primary)
                        Text(app.summary + (app.isAvailable ? "" : " (\(strings.stateNotAvailable))"))
                            .haFont(.system(size: 14))
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.leading)
                    }
                    Spacer(minLength: .zero)
                }
                HStack(spacing: DesignSystem.Spaces.one) {
                    if !isStoreListing {
                        AppStateLabel(state: app.state, operation: operation)
                    } else if app.isInstalledInStore {
                        HStack(spacing: DesignSystem.Spaces.half) {
                            MaterialDesignIconsImage(icon: .checkCircleIcon, size: 16)
                                .foregroundStyle(Color.haSuccessColor)
                            Text(strings.stateInstalled)
                                .haFont(.system(size: 14))
                                .foregroundStyle(.secondary)
                        }
                    }
                    Spacer(minLength: DesignSystem.Spaces.one)
                    if showsUpdate {
                        AppTagLabel(
                            label: strings.stateUpdateAvailable,
                            icon: .arrowUpBoldCircleOutlineIcon,
                            variant: .brand
                        )
                    }
                    if app.stage == .experimental {
                        AppTagLabel(
                            label: strings.dashboardCapabilityStagesExperimental,
                            icon: .flaskIcon,
                            variant: .warning
                        )
                    } else if app.stage == .deprecated {
                        AppTagLabel(
                            label: strings.dashboardCapabilityStagesDeprecated,
                            icon: .alertDecagramOutlineIcon,
                            variant: .danger
                        )
                    }
                }
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
            .opacity(app.isAvailable ? 1 : 0.6)
            .background(
                Color.haCardBackground,
                in: RoundedRectangle(cornerRadius: radii(DesignSystem.CornerRadius.oneAndHalf))
            )
            .overlay {
                RoundedRectangle(cornerRadius: radii(DesignSystem.CornerRadius.oneAndHalf))
                    .strokeBorder(Color(uiColor: .separator), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}

#Preview {
    VStack {
        AppCardView(
            host: DashboardAppsPreviewFixtures.host(),
            app: DashboardAppsPreviewServer.app("core_mosquitto")
        ) {}
    }
    .padding()
}
