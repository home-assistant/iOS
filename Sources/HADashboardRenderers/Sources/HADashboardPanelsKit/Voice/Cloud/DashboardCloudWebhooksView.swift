import HADashboardUIKit
import SwiftUI

/// The server's webhooks and the public addresses Cloud gives them (`cloud-webhooks`): each
/// webhook with a switch that gives it one, or the way to the one it has; the companion apps' in a
/// card of their own; and what webhooks are for.
struct DashboardCloudWebhooksView<Host: DashboardVoiceHost>: View {
    @Environment(\.dashboardVoiceStrings) private var strings
    @Environment(\.openURL) private var openURL
    @ObservedObject var host: Host
    let status: CloudStatus
    let onChange: () -> Void
    /// `nil` until the server's webhooks are read.
    @State private var webhooks: CloudWebhookList?
    /// The public addresses, as last known here: the status's, and what was just made or removed.
    @State private var cloudhooks: [String: CloudWebhook] = [:]
    /// The webhooks whose public address is being made or removed.
    @State private var inProgress: Set<String> = []
    @State private var managed: Webhook?
    @State private var failure: String?

    private enum Constants {
        static var documentation: URL? { URL(string: "https://www.nabucasa.com/config/webhooks/") }
        static var integrations: String { "/config/integrations" }
        static var newAutomation: String { "/config/automation/edit/new" }
    }

    var body: some View {
        let cloud = strings.cloud
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.three) {
                DashboardCloudCard(title: cloud.webhooksTitle) {
                    DashboardCloudParagraph(cloud.webhooksInfo)
                    if let webhooks {
                        if webhooks.isEmpty {
                            noWebhooks
                        } else {
                            rows(webhooks.custom)
                        }
                    } else {
                        Text(cloud.webhooksLoading)
                            .font(DesignSystem.Font.body)
                    }
                } actions: {
                    Button(cloud.webhooksLearnMore) {
                        if let url = Constants.documentation {
                            openURL(url)
                        }
                    }
                    .buttonStyle(.haCompact(.brand, appearance: .plain))
                }
                if let mobile = webhooks?.mobile, !mobile.isEmpty {
                    DashboardCloudCard(title: cloud.webhooksCompanionTitle) {
                        DashboardCloudParagraph(cloud.webhooksCompanionInfo)
                        rows(mobile)
                    }
                }
                DashboardCloudCard(title: cloud.webhooksAboutTitle) {
                    DashboardCloudParagraph(cloud.webhooksAboutInfo)
                    DashboardCloudBullets(cloud.webhooksExamples)
                    Text(cloud.webhooksAboutNote)
                        .font(DesignSystem.Font.footnote)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .task {
            cloudhooks = status.preferences.cloudhooks
            await load()
        }
        .onChange(of: status.preferences.cloudhooks) { newValue in
            cloudhooks = newValue
        }
        .dashboardCloudErrorAlert($failure, title: cloud.errorTitle, ok: cloud.ok)
        .sheet(isPresented: Binding(
            get: { managed != nil },
            set: { isPresented in
                if !isPresented {
                    managed = nil
                }
            }
        )) {
            NavigationStack {
                if let webhook = managed, let cloudhook = cloudhooks[webhook.webhookId] {
                    DashboardCloudhookView(webhook: webhook, cloudhook: cloudhook) {
                        managed = nil
                        Task { await disable(webhook) }
                    }
                }
            }
            .modifier(host.surroundings())
        }
    }

    /// What the card says when there is no webhook, with the two ways to get one.
    private var noWebhooks: some View {
        let cloud = strings.cloud
        return VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            Text(cloud.webhooksNone)
                .font(DesignSystem.Font.body)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: DesignSystem.Spaces.two) {
                DashboardVoiceLink(host: host, address: Constants.integrations) {
                    Text(cloud.webhooksIntegrations)
                }
                DashboardVoiceLink(host: host, address: Constants.newAutomation) {
                    Text(cloud.webhooksAutomation)
                }
            }
            .buttonStyle(.linkButton)
        }
    }

    private func rows(_ webhooks: [Webhook]) -> some View {
        VStack(alignment: .leading, spacing: .zero) {
            ForEach(webhooks) { webhook in
                HStack(spacing: DesignSystem.Spaces.one) {
                    VStack(alignment: .leading, spacing: DesignSystem.Spaces.micro) {
                        Text(webhook.title)
                            .font(.system(size: 14))
                        Text(webhook.webhookId)
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
                    control(for: webhook)
                }
                .padding(.vertical, DesignSystem.Spaces.one)
                .frame(minHeight: 48)
            }
        }
    }

    @ViewBuilder
    private func control(for webhook: Webhook) -> some View {
        if inProgress.contains(webhook.webhookId) {
            ProgressView()
        } else if cloudhooks[webhook.webhookId] != nil {
            Button(strings.cloud.webhooksManage) {
                managed = webhook
            }
            .buttonStyle(.haCompact(.brand, appearance: .plain))
        } else {
            Toggle(webhook.name, isOn: Binding(
                get: { false },
                set: { isOn in
                    if isOn {
                        Task { await enable(webhook) }
                    }
                }
            ))
            .labelsHidden()
            .toggleStyle(.haSwitch)
        }
    }

    private func load() async {
        guard host.context.hass.components.contains("webhook") else {
            webhooks = CloudWebhookList()
            return
        }
        webhooks = await CloudWebhookList(webhooks: host.voice(.webhooks, Webhook.list(from:)) ?? [])
    }

    /// Gives a webhook a public address (`_enableWebhook`), then shows it, unless others are
    /// still being made.
    private func enable(_ webhook: Webhook) async {
        let id = webhook.webhookId
        guard !inProgress.contains(id) else {
            return
        }
        inProgress.insert(id)
        let answer = await host.voice(.createCloudhook(webhookId: id))
        inProgress.remove(id)
        switch answer {
        case let .success(value):
            cloudhooks[id] = CloudWebhook(value: value) ?? CloudWebhook(webhookId: id)
            onChange()
            if inProgress.isEmpty {
                managed = webhook
            }
        case let .failure(error):
            failure = error.message ?? strings.cloud.unknownError
        }
    }

    /// Takes a webhook's public address away (`_disableWebhook`), once the user said so.
    private func disable(_ webhook: Webhook) async {
        let id = webhook.webhookId
        inProgress.insert(id)
        let answer = await host.voice(.deleteCloudhook(webhookId: id))
        inProgress.remove(id)
        if case let .failure(error) = answer {
            failure = [strings.cloud.webhooksDisableError, error.message].compactMap { $0 }.joined(separator: " ")
            return
        }
        cloudhooks[id] = nil
        onChange()
    }
}

#Preview {
    NavigationStack {
        DashboardCloudWebhooksView(
            host: DashboardVoicePreviewHost(),
            status: CloudStatus(value: DashboardCloudPreviewFixtures.loggedIn),
            onChange: {}
        )
    }
    .environmentObject(DashboardVoicePreviewFixtures.context)
}
