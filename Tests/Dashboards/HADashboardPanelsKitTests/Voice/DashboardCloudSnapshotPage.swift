import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI

/// The pages of Home Assistant Cloud in their main states, as the snapshot tests draw them on the
/// fixture host: the ones of someone who is not signed in, then the ones of someone who is.
enum DashboardCloudSnapshotPage: String, CaseIterable {
    case start
    case login
    case register
    case forgotPassword
    case account
    case remote
    case textToSpeech
    case iceServers
    case webhooks
    case companion
    case backup

    private var page: CloudPage {
        switch self {
        case .start: .start
        case .login: .login
        case .register: .register
        case .forgotPassword: .forgotPassword
        case .account: .account
        case .remote: .remote
        case .textToSpeech: .voiceAssistants
        case .iceServers: .webrtc
        case .webhooks: .webhooks
        case .companion: .companion
        case .backup: .backup
        }
    }

    /// Taller than a phone, so the whole of the longer pages is drawn.
    var size: CGSize {
        CGSize(width: 402, height: 1500)
    }

    @MainActor
    @ViewBuilder
    func view() -> some View {
        let host = Self.host(isLoggedIn: page.requiresLogin)
        NavigationStack {
            DashboardCloudPage(host: host, page: page)
        }
        .environmentObject(host.context)
    }

    @MainActor
    private static func host(isLoggedIn: Bool) -> DashboardVoicePreviewHost {
        let host = DashboardVoicePreviewHost()
        if isLoggedIn {
            host.server.cloudStatus = DashboardCloudPreviewFixtures.loggedIn
        }
        return host
    }
}
