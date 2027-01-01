import HADashboardUIKit
import SwiftUI

/// What Home Assistant Cloud brings the companion apps (`cloud-companion-pref`): two cards that
/// say it, nothing to set.
struct DashboardCloudCompanionView: View {
    @Environment(\.dashboardVoiceStrings) private var strings
    @Environment(\.openURL) private var openURL

    private enum Constants {
        static var documentation: URL? { URL(string: "https://companion.home-assistant.io/") }
    }

    var body: some View {
        let cloud = strings.cloud
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.three) {
                DashboardCloudCard(title: cloud.companionConnectedTitle) {
                    DashboardCloudParagraph(cloud.companionConnectedIntro)
                    DashboardCloudBullets(cloud.companionBullets)
                } actions: {
                    Button(cloud.learnMore) {
                        if let url = Constants.documentation {
                            openURL(url)
                        }
                    }
                    .buttonStyle(.haCompact(.brand, appearance: .plain))
                }
                DashboardCloudCard(title: cloud.companionWebhookTitle) {
                    DashboardCloudParagraph(cloud.companionWebhookInfoOne)
                    DashboardCloudParagraph(cloud.companionWebhookInfoTwo)
                }
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

#Preview {
    NavigationStack {
        DashboardCloudCompanionView()
    }
}
