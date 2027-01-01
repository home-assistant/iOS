import HADashboardUIKit
import SwiftUI

/// The chips of an app's page (`ha-chip-set.capabilities`): its stage, its security rating and
/// what it may reach, each explained when chosen, and that the system manages it.
struct AppCapabilityChips: View {
    @Environment(\.dashboardAppsStrings) private var strings
    let app: SupervisorApp
    let onExplain: (AppNotice) -> Void

    var body: some View {
        FlowLayout(spacing: DesignSystem.Spaces.one) {
            ForEach(app.capabilities, id: \.self) { capability in
                HAAssistChip(label(capability).leadingCapitalized, icon: icon(capability), filled: true) {
                    onExplain(AppNotice(title: title(capability), text: explanation(capability)))
                }
                .tint(tint(capability))
            }
            if app.isSystemManaged {
                HAAssistChip(strings.dashboardSystemManagedBadge, icon: .homeAssistantIcon, filled: true) {
                    onExplain(AppNotice(
                        title: strings.dashboardSystemManagedTitle,
                        text: strings.dashboardSystemManagedDescription
                    ))
                }
            }
        }
    }

    private func label(_ capability: AppCapability) -> String {
        switch capability {
        case .stage:
            app.stage == .deprecated
                ? strings.dashboardCapabilityStagesDeprecated
                : strings.dashboardCapabilityStagesExperimental
        case .rating: strings.dashboardCapabilityLabelRating
        case .hostNetwork: strings.dashboardCapabilityLabelHost
        case .fullAccess: strings.dashboardCapabilityLabelHardware
        case .homeAssistantAPI: strings.dashboardCapabilityLabelCore
        case .supervisorAPI: roleName
        case .dockerAPI: strings.dashboardCapabilityLabelDocker
        case .hostPID: strings.dashboardCapabilityLabelHostPid
        case .appArmor: strings.dashboardCapabilityLabelApparmor
        case .authAPI: strings.dashboardCapabilityLabelAuth
        case .ingress: strings.dashboardCapabilityLabelIngress
        case .signed: strings.dashboardCapabilityLabelSigned
        case .unknown: ""
        }
    }

    private var roleName: String {
        switch app.role {
        case .manager: strings.dashboardCapabilityRoleManager
        case .default: strings.dashboardCapabilityRoleDefault
        case .homeassistant: strings.dashboardCapabilityRoleHomeassistant
        case .backup: strings.dashboardCapabilityRoleBackup
        case .admin: strings.dashboardCapabilityRoleAdmin
        case .unknown: app.roleName
        }
    }

    private func icon(_ capability: AppCapability) -> MaterialDesignIcons {
        switch capability {
        case .stage: app.stage == .deprecated ? .exclamationThickIcon : .flaskIcon
        case .rating: MaterialDesignIcons(serversideValueNamed: "mdi:numeric-\(app.rating)", fallback: .helpCircleIcon)
        case .hostNetwork: .networkIcon
        case .fullAccess: .chipIcon
        case .homeAssistantAPI, .supervisorAPI: .homeAssistantIcon
        case .dockerAPI: .dockerIcon
        case .hostPID: .poundIcon
        case .appArmor: .shieldIcon
        case .authAPI: .keyIcon
        case .ingress: .cursorDefaultClickOutlineIcon
        case .signed: .linkLockIcon
        case .unknown: .helpCircleIcon
        }
    }

    /// The colour the frontend gives a chip: the stage's, the rating's band, and the AppArmor
    /// profile's.
    private func tint(_ capability: AppCapability) -> Color? {
        switch capability {
        case .stage:
            app.stage == .deprecated ? .haErrorColor : .haWarningColor
        case .rating:
            app.rating >= 6 ? .haSuccessColor : app.rating >= 3 ? .haWarningColor : .haErrorColor
        case .appArmor:
            app.appArmor == .profile ? .haSuccessColor : app.appArmor == .disable ? .haErrorColor : nil
        default:
            nil
        }
    }

    private func title(_ capability: AppCapability) -> String {
        switch capability {
        case .stage: strings.dashboardCapabilityStageTitle
        case .rating: strings.dashboardCapabilityRatingTitle
        case .hostNetwork: strings.dashboardCapabilityHostNetworkTitle
        case .fullAccess: strings.dashboardCapabilityFullAccessTitle
        case .homeAssistantAPI: strings.dashboardCapabilityHomeassistantApiTitle
        case .supervisorAPI: strings.dashboardCapabilityHassioApiTitle
        case .dockerAPI: strings.dashboardCapabilityDockerApiTitle
        case .hostPID: strings.dashboardCapabilityHostPidTitle
        case .appArmor: strings.dashboardCapabilityApparmorTitle
        case .authAPI: strings.dashboardCapabilityAuthApiTitle
        case .ingress: strings.dashboardCapabilityIngressTitle
        case .signed: strings.dashboardCapabilitySignedTitle
        case .unknown: ""
        }
    }

    private func explanation(_ capability: AppCapability) -> String {
        switch capability {
        case .stage: strings.dashboardCapabilityStageDescription
        case .rating: strings.dashboardCapabilityRatingDescription(String(AppCapability.maximumRating))
        case .hostNetwork: strings.dashboardCapabilityHostNetworkDescription
        case .fullAccess: strings.dashboardCapabilityFullAccessDescription
        case .homeAssistantAPI: strings.dashboardCapabilityHomeassistantApiDescription
        case .supervisorAPI: strings.dashboardCapabilityHassioApiDescription
        case .dockerAPI: strings.dashboardCapabilityDockerApiDescription
        case .hostPID: strings.dashboardCapabilityHostPidDescription
        case .appArmor: strings.dashboardCapabilityApparmorDescription
        case .authAPI: strings.dashboardCapabilityAuthApiDescription
        case .ingress: strings.dashboardCapabilityIngressDescription
        case .signed: strings.dashboardCapabilitySignedDescription
        case .unknown: ""
        }
    }
}

#Preview {
    AppCapabilityChips(app: DashboardAppsPreviewServer.app("a0d7b954_ssh")) { _ in }
        .padding()
}
