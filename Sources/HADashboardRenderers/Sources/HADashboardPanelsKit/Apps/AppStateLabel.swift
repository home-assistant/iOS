import HADashboardUIKit
import SwiftUI

/// What an app is doing, as a dot in the state's colour and its name, or the install or uninstall
/// that runs for it (`supervisor-apps-state`).
struct AppStateLabel: View {
    @Environment(\.dashboardAppsStrings) private var strings
    let state: AppState
    var operation: AppOperation?

    private var color: Color {
        switch state {
        case .started: .haSuccessColor
        case .startup: .haWarningColor
        case .error: .haErrorColor
        case .stopped, .unknown: .secondary
        }
    }

    private var name: String {
        switch state {
        case .started: strings.dashboardCapabilityStateStarted
        case .stopped: strings.dashboardCapabilityStateStopped
        case .error: strings.dashboardCapabilityStateError
        case .startup: strings.dashboardCapabilityStateStartup
        case .unknown: strings.dashboardCapabilityStateUnknown
        }
    }

    var body: some View {
        HStack(spacing: DesignSystem.Spaces.one) {
            switch operation {
            case .install, .uninstall:
                ProgressView()
                    .controlSize(.mini)
                Text(operation == .install ? strings.stateInstalling : strings.stateUninstalling)
            case nil, .unknown:
                if state == .unknown {
                    MaterialDesignIconsImage(icon: .helpCircleIcon, size: 14)
                } else {
                    Circle()
                        .fill(color)
                        .frame(width: 8, height: 8)
                }
                Text(name)
            }
        }
        .haFont(.system(size: 14))
        .foregroundStyle(.secondary)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    VStack(alignment: .leading, spacing: 12) {
        AppStateLabel(state: .started)
        AppStateLabel(state: .stopped)
        AppStateLabel(state: .unknown)
        AppStateLabel(state: .stopped, operation: .install)
    }
    .padding()
}
