import HADashboardUIKit
import SwiftUI

/// A page of Home Assistant Cloud's settings (`ha-config-cloud` and its routes), to be pushed in a
/// navigation stack: what Cloud is and how to sign in or up for someone who is not signed in, the
/// account and its features for someone who is. A page that does not fit who is signed in gives
/// way to the one that does, as the frontend guards them.
public struct DashboardCloudPage<Host: DashboardVoiceHost>: View {
    @ObservedObject private var host: Host
    @StateObject private var session = DashboardCloudSession()
    private let page: CloudPage

    public init(host: Host, page: CloudPage) {
        self.host = host
        self.page = page
    }

    public var body: some View {
        DashboardCloudContent(host: host, session: session, page: page, isPushed: false)
    }
}

#Preview("Signed out") {
    NavigationStack {
        DashboardCloudPage(host: DashboardVoicePreviewHost(), page: .start)
    }
    .environmentObject(DashboardVoicePreviewFixtures.context)
}

#Preview("Signed in") {
    let host = DashboardVoicePreviewHost()
    host.server.cloudStatus = DashboardCloudPreviewFixtures.loggedIn
    return NavigationStack {
        DashboardCloudPage(host: host, page: .account)
    }
    .environmentObject(DashboardVoicePreviewFixtures.context)
}
