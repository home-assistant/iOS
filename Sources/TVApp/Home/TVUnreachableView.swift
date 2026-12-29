import Shared
import SwiftUI

/// Said when the server does not answer and there is nothing from last time to show. The TV keeps
/// trying meanwhile, so there is nothing to press but the way out.
struct TVUnreachableView: View {
    @EnvironmentObject private var session: TVSession

    let serverName: String

    var body: some View {
        VStack(spacing: 40) {
            MaterialIcon(icon: .wifiAlertIcon, size: 130)
                .foregroundStyle(.secondary)
            Text(L10n.TvApp.Home.unreachable(serverName))
                .font(.system(size: 48, weight: .bold))
            Text(L10n.TvApp.Home.unreachableMessage)
                .font(.system(size: 31))
                .foregroundStyle(.secondary)
            Button(L10n.TvApp.Settings.signOut) {
                session.signOut()
            }
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: 1200)
    }
}

#Preview {
    TVUnreachableView(serverName: "Home")
        .environmentObject(TVSession())
}
