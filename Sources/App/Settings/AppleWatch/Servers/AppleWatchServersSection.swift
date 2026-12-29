import Shared
import SwiftUI

/// The servers in the watch's settings, each with a page of its own.
struct AppleWatchServersSection: View {
    @ObservedObject var signIn: AppleWatchSignInStore = .shared
    @ObservedObject var settings: AppleWatchServerSettingsStore
    var servers: [Server] = Current.servers.all

    var body: some View {
        // A watch app that knows nothing of its own sign-in knows nothing of the rest either.
        if !signIn.states.isEmpty {
            Section {
                ForEach(servers, id: \.identifier) { server in
                    NavigationLink {
                        AppleWatchServerView(server: server, signIn: signIn, settings: settings)
                    } label: {
                        VStack(alignment: .leading, spacing: DesignSystem.Spaces.micro) {
                            Text(server.info.name)
                            AppleWatchSignInStateLabel(
                                state: signIn.state(of: server),
                                detail: settings.settings(for: server).isShown
                                    ? nil
                                    : L10n.Settings.AppleWatch.Server.hidden
                            )
                            .font(.subheadline)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
            } header: {
                Text(L10n.Settings.AppleWatch.SignIn.servers)
            }
        }
    }
}

#Preview {
    NavigationStack {
        List {
            AppleWatchServersSection(settings: AppleWatchServerSettingsStore(), servers: [ServerFixture.standard])
        }
    }
}
