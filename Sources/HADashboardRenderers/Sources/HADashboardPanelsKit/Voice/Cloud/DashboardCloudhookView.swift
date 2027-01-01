import HADashboardUIKit
import SwiftUI

/// The public address Cloud gives a webhook (`dialog-manage-cloudhook`), in a sheet: the address
/// to copy, the documentation of what listens on it, and the way to take the address away, which
/// asks first.
struct DashboardCloudhookView: View {
    @Environment(\.dashboardVoiceStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    let webhook: Webhook
    let cloudhook: CloudWebhook
    /// The user said to take the address away.
    let onDisable: () -> Void
    @State private var isConfirmingDisable = false

    private enum Constants {
        static var documentation: String { "https://www.home-assistant.io" }
    }

    var body: some View {
        let cloud = strings.cloud
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                if cloudhook.isManaged {
                    DashboardCloudParagraph(cloud.cloudhookManaged)
                } else {
                    VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                        DashboardCloudParagraph(cloud.cloudhookDisableInfo)
                        Button(cloud.cloudhookDisableLink) {
                            isConfirmingDisable = true
                        }
                        .buttonStyle(.linkButton)
                    }
                }
                DashboardCloudCopyField(label: cloud.copyLink, value: cloudhook.cloudhookURL)
                Button(cloud.cloudhookDocumentation) {
                    if let url = URL(string: Constants.documentation + webhook.documentationPath) {
                        openURL(url)
                    }
                }
                .buttonStyle(.haCompact(.brand, appearance: .plain))
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .navigationTitle(cloud.cloudhookFor(webhook.name))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                CloseButton()
            }
        }
        .alert(cloud.cloudhookDisableTitle, isPresented: $isConfirmingDisable) {
            Button(cloud.disable, role: .destructive, action: onDisable)
            Button(cloud.cancel, role: .cancel) {}
        } message: {
            Text(cloud.cloudhookDisableText(webhook.name))
        }
    }
}

#Preview {
    NavigationStack {
        DashboardCloudhookView(
            webhook: Webhook(webhookId: "abc", domain: "automation", name: "Doorbell pressed"),
            cloudhook: CloudWebhook(webhookId: "abc", cloudhookURL: "https://hooks.nabu.casa/gAAAAABexample"),
            onDisable: {}
        )
    }
}
