import HADashboardUIKit
import SwiftUI

/// The servers camera streams go through (`cloud-ice-servers-pref`): one switch, and what it is for.
struct DashboardCloudIceServersView<Host: DashboardVoiceHost>: View {
    @Environment(\.dashboardVoiceStrings) private var strings
    @Environment(\.openURL) private var openURL
    @ObservedObject var host: Host
    let status: CloudStatus
    let onChange: () -> Void
    @StateObject private var changes = DashboardCloudChanges()

    private enum Constants {
        static var documentation: URL? { URL(string: "https://www.nabucasa.com/config/webrtc/") }
    }

    var body: some View {
        let cloud = strings.cloud
        let isEnabled = changes.binding(
            "ice_servers",
            current: status.preferences.usesCloudIceServers,
            send: { isOn in
                let change = CloudPreferencesChange(usesCloudIceServers: isOn)
                if case let .failure(error) = await host.voice(.updateCloudPreferences(change)) {
                    return error.message ?? cloud.unknownError
                }
                return nil
            },
            onChange: onChange
        )
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.three) {
                DashboardCloudCard(title: cloud.iceServersTitle) {
                    Toggle(cloud.iceServersTitle, isOn: isEnabled)
                        .labelsHidden()
                        .toggleStyle(.haSwitch)
                } content: {
                    DashboardCloudParagraph(cloud.iceServersInfo)
                } actions: {
                    Button(cloud.learnMore) {
                        if let url = Constants.documentation {
                            openURL(url)
                        }
                    }
                    .buttonStyle(.haCompact(.brand, appearance: .plain))
                }
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .onChange(of: status) { _ in
            changes.statusChanged()
        }
        .dashboardCloudErrorAlert($changes.errorMessage, title: cloud.errorTitle, ok: cloud.ok)
    }
}

#Preview {
    NavigationStack {
        DashboardCloudIceServersView(
            host: DashboardVoicePreviewHost(),
            status: CloudStatus(value: DashboardCloudPreviewFixtures.loggedIn),
            onChange: {}
        )
    }
}
