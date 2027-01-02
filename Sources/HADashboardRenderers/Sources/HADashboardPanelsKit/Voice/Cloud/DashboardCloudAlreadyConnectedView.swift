import HADashboardUIKit
import SwiftUI

/// What is said when the account is signed in to another Home Assistant
/// (`dialog-cloud-already-connected`), in a sheet: which one, what signing in here does to it, and
/// the choice to go on or not.
struct DashboardCloudAlreadyConnectedView: View {
    @Environment(\.dashboardVoiceStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    let instance: CloudOtherInstance
    let onLogInHere: () -> Void
    let onClose: () -> Void
    @State private var isIPRevealed = false

    var body: some View {
        let cloud = strings.cloud
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                DashboardCloudParagraph(cloud.alreadyConnectedDescription)
                HAGroupedList(header: cloud.alreadyConnectedOther) {
                    if let name = instance.name {
                        HAListItemValue(label: cloud.alreadyConnectedName, value: name)
                    }
                    if let version = instance.version {
                        HAListItemValue(label: cloud.alreadyConnectedVersion, value: version)
                    }
                    if let address = instance.remoteIPAddress {
                        HAListItemValue(label: cloud.alreadyConnectedIP) {
                            HStack(spacing: DesignSystem.Spaces.one) {
                                Text(isIPRevealed ? address : instance.maskedIPAddress ?? address)
                                Button {
                                    isIPRevealed.toggle()
                                } label: {
                                    MaterialDesignIconsImage(icon: isIPRevealed ? .eyeOffIcon : .eyeIcon, size: 20)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(
                                    isIPRevealed ? cloud.alreadyConnectedHideIP : cloud.alreadyConnectedShowIP
                                )
                            }
                        }
                    }
                    if let connectedAt = instance.connectedAt {
                        HAListItemValue(
                            label: cloud.alreadyConnectedAt,
                            value: context.presenter.dateTimeWithSecondsText(connectedAt)
                        )
                    }
                }
                HAAlertView(
                    cloud.alreadyConnectedBackupsText,
                    title: cloud.alreadyConnectedBackupsTitle,
                    alertType: .info
                )
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .dashboardBottomButtons {
            Button(action: onLogInHere) {
                Text(cloud.alreadyConnectedLogInHere)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.primaryButton(fill: .haErrorColor))
        }
        .navigationTitle(cloud.alreadyConnectedHeading)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                CloseButton(alternativeAction: onClose)
            }
        }
    }
}

#Preview {
    NavigationStack {
        DashboardCloudAlreadyConnectedView(
            instance: CloudOtherInstance(
                remoteIPAddress: "203.0.113.7",
                connectedAt: Date(timeIntervalSince1970: 1_797_791_400),
                name: "Cabin",
                version: "2026.12.1"
            ),
            onLogInHere: {},
            onClose: {}
        )
    }
    .environmentObject(DashboardVoicePreviewFixtures.context)
}
