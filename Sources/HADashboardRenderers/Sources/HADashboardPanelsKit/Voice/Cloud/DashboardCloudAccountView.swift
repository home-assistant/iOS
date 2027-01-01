import HADashboardUIKit
import SwiftUI

/// The account signed in to Home Assistant Cloud (`cloud-account`, `cloud-account-overview`): a
/// word of thanks with how the subscription stands, the features and where each is set up, and
/// the account itself with the way out.
struct DashboardCloudAccountView<Host: DashboardVoiceHost>: View {
    @Environment(\.dashboardVoiceStrings) private var strings
    @Environment(\.openURL) private var openURL
    @ObservedObject var host: Host
    let status: CloudStatus
    /// Tells whoever holds the status to read it again.
    let onChange: () -> Void
    @State private var subscription: CloudSubscription?
    /// `nil` until the server's webhooks are read, so that none is not claimed before.
    @State private var webhooks: [Webhook]?
    @State private var isEmailRevealed = false
    @State private var isConfirmingSignOut = false
    @State private var failure: String?

    private enum Constants {
        static var account: URL? { URL(string: "https://account.nabucasa.com") }
        static var iconSize: CGFloat { 24 }
    }

    private var accountState: CloudAccountState {
        CloudAccountState(status: subscription?.status, isActive: status.hasActiveSubscription)
    }

    private var renewalDate: String {
        subscription?.planRenewalDate.map(host.context.presenter.dateText) ?? strings.cloud.gettingRenewalDate
    }

    var body: some View {
        let cloud = strings.cloud
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.three) {
                summaryCard
                featuresCard
                accountCard
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .alert(cloud.signOutConfirm, isPresented: $isConfirmingSignOut) {
            Button(cloud.yes, role: .destructive) {
                Task { await signOut() }
            }
            Button(cloud.no, role: .cancel) {}
        }
        .dashboardCloudErrorAlert($failure, title: cloud.errorTitle, ok: cloud.ok)
        .task {
            await load()
        }
    }

    private var summaryCard: some View {
        let cloud = strings.cloud
        let state = accountState
        return HACard {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.oneAndHalf) {
                Text(cloud.thankYouTitle)
                    .font(DesignSystem.Font.title.bold())
                    .accessibilityAddTraits(.isHeader)
                DashboardCloudParagraph(cloud.thankYouNote)
                DashboardCloudParagraph(cloud.fundingNote)
                if state == .trial || state == .canceled || state == .expired {
                    HAAlertView(
                        title: cloud.subscriptionAlertTitle(state),
                        alertType: state == .expired ? .error : .warning,
                        narrow: true
                    ) {
                        Text(cloud.subscriptionAlertText(state, renewalDate))
                    } action: {
                        Button(cloud.subscriptionAlertAction(state)) {
                            openAccount()
                        }
                        .buttonStyle(.haCompact())
                    }
                }
            }
            .padding(DesignSystem.Spaces.two)
        }
    }

    private var featuresCard: some View {
        let cloud = strings.cloud
        let preferences = status.preferences
        let remote = CloudFeatureStatus(remoteOf: status)
        let cameras = CloudFeatureStatus(
            isEnabled: preferences.usesCloudIceServers,
            hasActiveSubscription: status.hasActiveSubscription
        )
        return VStack(alignment: .leading, spacing: DesignSystem.Spaces.oneAndHalf) {
            Text(cloud.featuresTitle)
                .font(DesignSystem.Font.title2)
                .accessibilityAddTraits(.isHeader)
            DashboardCloudParagraph(cloud.featuresIntro)
            HAGroupedList {
                featureRow(.earthIcon, cloud.featureRemote, address: VoiceRoute.cloud(.remote).address) {
                    DashboardCloudStatusLine(dot: remote.dot, text: cloud.featureStatus(remote))
                }
                // The backup's state is the backups pages' to read: left unsaid, as the frontend
                // leaves it while it does not know.
                featureRow(.backupRestoreIcon, cloud.featureBackups, address: VoiceRoute.cloud(.backup).address) {
                    EmptyView()
                }
                featureRow(.microphoneIcon, cloud.featureVoice, address: VoiceRoute.cloud(.voiceAssistants).address) {
                    supporting(cloud.featureVoiceSub)
                }
                featureRow(.cellphoneIcon, cloud.featureCompanion, address: VoiceRoute.cloud(.companion).address) {
                    supporting(cloud.featureCompanionSub)
                }
                featureRow(
                    .microphoneMessageIcon,
                    cloud.featureAlexaGoogle,
                    address: "/config/voice-assistants/assistants?historyBack=1"
                ) {
                    supporting(cloud.assistantLinks(CloudAssistantLinks(of: status)))
                }
                featureRow(.videoIcon, cloud.featureCameras, address: VoiceRoute.cloud(.webrtc).address) {
                    DashboardCloudStatusLine(dot: cameras.dot, text: cloud.featureStatus(cameras))
                }
                featureRow(.webhookIcon, cloud.featureWebhooks, address: VoiceRoute.cloud(.webhooks).address) {
                    if let webhooks {
                        supporting(cloud.webhooksActive(
                            CloudWebhookList.activeCount(of: webhooks, cloudhooks: preferences.cloudhooks)
                        ))
                    }
                }
            }
        }
    }

    private var accountCard: some View {
        let cloud = strings.cloud
        return DashboardCloudCard(title: cloud.nabuCasaAccount) {
            VStack(alignment: .leading, spacing: .zero) {
                HAListItemBase {
                    HAListItemText(
                        headline: cloud.email,
                        supportingText: isEmailRevealed ? status.email : status.maskedEmail
                    )
                } start: {
                    EmptyView()
                } end: {
                    Button {
                        isEmailRevealed.toggle()
                    } label: {
                        MaterialDesignIconsImage(
                            icon: isEmailRevealed ? .eyeOffIcon : .eyeIcon,
                            size: Constants.iconSize
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(isEmailRevealed ? cloud.hideEmail : cloud.showEmail)
                }
                HAListItemBase {
                    HAListItemText(
                        headline: cloud.subscription,
                        supportingText: cloud.subscriptionDetail(accountState, renewalDate)
                    )
                } start: {
                    EmptyView()
                } end: {
                    EmptyView()
                }
            }
            .padding(.horizontal, -DesignSystem.Spaces.two)
        } actions: {
            Button(cloud.signOut) {
                isConfirmingSignOut = true
            }
            .buttonStyle(.haCompact(.danger, appearance: .plain))
            Button(cloud.manageAccount) {
                openAccount()
            }
            .buttonStyle(.haCompact())
        }
    }

    /// A row of the features: its icon, its name, how it stands, and the page it leads to.
    private func featureRow(
        _ icon: MaterialDesignIcons,
        _ title: String,
        address: String,
        @ViewBuilder supporting: () -> some View
    ) -> some View {
        let supporting = supporting()
        return DashboardVoiceLink(host: host, address: address) {
            HStack(spacing: DesignSystem.Spaces.two) {
                MaterialDesignIconsImage(icon: icon, size: Constants.iconSize)
                    .foregroundStyle(Color(uiColor: .label).opacity(0.75))
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.micro) {
                    Text(title)
                        .font(.system(size: 14))
                        .foregroundStyle(Color(uiColor: .label))
                    supporting
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                MaterialDesignIconsImage(icon: .chevronRightIcon, size: Constants.iconSize)
                    .foregroundStyle(Color(uiColor: .label).opacity(0.75))
            }
            .padding(DesignSystem.Spaces.oneAndHalf)
            .frame(maxWidth: .infinity, minHeight: 48)
            .background(Color.haCardBackground)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func supporting(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 12))
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.leading)
    }

    private func openAccount() {
        if let url = Constants.account {
            openURL(url)
        }
    }

    private func load() async {
        subscription = await host.voice(.cloudSubscription, CloudSubscription.init(value:))
        // Whoever has a subscription Cloud does not hold for connected yet is asked again.
        if subscription?.provider != nil, status.connection != .connected {
            onChange()
        }
        if host.context.hass.components.contains("webhook") {
            webhooks = await host.voice(.webhooks, Webhook.list(from:))
        }
    }

    /// Signs out (`_logoutFromCloud`), once the user said so.
    private func signOut() async {
        if case let .failure(error) = await host.voice(.cloudLogout) {
            failure = error.message ?? strings.cloud.unknownError
        }
        onChange()
    }
}

#Preview {
    let host = DashboardVoicePreviewHost()
    host.server.cloudStatus = DashboardCloudPreviewFixtures.loggedIn
    return NavigationStack {
        DashboardCloudAccountView(
            host: host,
            status: CloudStatus(value: DashboardCloudPreviewFixtures.loggedIn),
            onChange: {}
        )
    }
    .environmentObject(DashboardVoicePreviewFixtures.context)
}
