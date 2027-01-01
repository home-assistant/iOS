import HADashboardUIKit
import SwiftUI

/// Remote access through Home Assistant Cloud (`cloud-remote-pref`): where the certificate is
/// until it is ready, then the switch, the address the server is reached at, and the security
/// options with the certificate's details.
struct DashboardCloudRemoteView<Host: DashboardVoiceHost>: View {
    @Environment(\.dashboardVoiceStrings) private var strings
    @Environment(\.openURL) private var openURL
    @ObservedObject var host: Host
    let status: CloudStatus
    let onChange: () -> Void
    @StateObject private var changes = DashboardCloudChanges()
    @State private var isShowingCertificate = false

    private enum Constants {
        static var documentation: URL? { URL(string: "https://www.nabucasa.com/config/remote/") }
        static var customDomain: URL? { URL(string: "https://support.nabucasa.com/hc/en-us/articles/26497540527517") }
    }

    var body: some View {
        let cloud = strings.cloud
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.three) {
                if status.isRemoteReady {
                    remoteCard
                    securityCard
                    Button {
                        if let url = Constants.customDomain {
                            openURL(url)
                        }
                    } label: {
                        HATipView(cloud.remoteTipCustomDomain)
                    }
                    .buttonStyle(.plain)
                } else {
                    HACard {
                        Text(cloud.remotePreparing(status.remoteCertificateStatus))
                            .font(DesignSystem.Font.body)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(DesignSystem.Spaces.two)
                    }
                }
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .onChange(of: status) { _ in
            changes.statusChanged()
        }
        .dashboardCloudErrorAlert($changes.errorMessage, title: cloud.errorTitle, ok: cloud.ok)
        .sheet(isPresented: $isShowingCertificate) {
            NavigationStack {
                if let certificate = status.remoteCertificate {
                    DashboardCloudCertificateView(certificate: certificate)
                }
            }
            .modifier(host.surroundings())
        }
    }

    private var remoteCard: some View {
        let cloud = strings.cloud
        let isEnabled = changes.binding(
            "remote",
            current: status.preferences.isRemoteEnabled,
            send: { isOn in
                await failure(of: isOn ? .connectCloudRemote : .disconnectCloudRemote)
            },
            onChange: onChange
        )
        return DashboardCloudCard(title: cloud.remoteTitle) {
            Toggle(cloud.remoteTitle, isOn: isEnabled)
                .labelsHidden()
                .toggleStyle(.haSwitch)
        } content: {
            if status.connection == .connecting, let reason = status.lastDisconnectReason {
                HAAlertView("", title: reason, alertType: .warning)
            }
            if !status.isRemoteConnected, status.preferences.isRemoteEnabled {
                HAAlertView("", title: cloud.remoteReconnecting)
            }
            DashboardCloudParagraph(cloud.remoteInfo)
            if !status.isRemoteConnected {
                DashboardCloudParagraph(cloud.remoteWillBeAvailable)
            }
            if let url = status.remoteURL {
                DashboardCloudCopyField(
                    label: cloud.copyLink,
                    value: url,
                    maskedValue: CloudObfuscation.obfuscate(url)
                )
            }
        } actions: {
            Button(cloud.learnHowItWorks) {
                if let url = Constants.documentation {
                    openURL(url)
                }
            }
            .buttonStyle(.haCompact(.brand, appearance: .plain))
        }
    }

    private var securityCard: some View {
        let cloud = strings.cloud
        let allowsRemoteEnable = changes.binding(
            "allow_remote_enable",
            current: status.preferences.allowsRemoteEnable,
            send: { isOn in
                await failure(of: .updateCloudPreferences(CloudPreferencesChange(allowsRemoteEnable: isOn)))
            },
            onChange: onChange
        )
        return DashboardCloudCard(title: cloud.remoteSecurityOptions) {
            HAListItemSwitch(
                headline: cloud.remoteExternalActivation,
                supportingText: cloud.remoteExternalActivationSecondary,
                isOn: allowsRemoteEnable
            )
            HStack(spacing: DesignSystem.Spaces.one) {
                HAListItemText(
                    headline: cloud.remoteCertificateInfo,
                    supportingText: status.remoteCertificate?.expireDate.map {
                        cloud.remoteCertificateExpire(host.context.presenter.dateText($0))
                    },
                    wrapsSupportingText: true
                )
                .frame(maxWidth: .infinity, alignment: .leading)
                Button(cloud.remoteMoreInfo) {
                    isShowingCertificate = true
                }
                .buttonStyle(.haCompact(.brand, appearance: .plain))
            }
        }
    }

    /// What the server said when it refused a change, or the words for when it said nothing;
    /// `nil` when it took it.
    private func failure(of request: VoiceServerRequest) async -> String? {
        if case let .failure(error) = await host.voice(request) {
            return error.message ?? strings.cloud.unknownError
        }
        return nil
    }
}

#Preview {
    NavigationStack {
        DashboardCloudRemoteView(
            host: DashboardVoicePreviewHost(),
            status: CloudStatus(value: DashboardCloudPreviewFixtures.loggedIn),
            onChange: {}
        )
    }
    .environmentObject(DashboardVoicePreviewFixtures.context)
}
