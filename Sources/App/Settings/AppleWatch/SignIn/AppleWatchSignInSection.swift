import Shared
import SwiftUI

/// How the watch is signed in to each server, in its settings, and the scanner for the code it shows.
struct AppleWatchSignInSection: View {
    @ObservedObject var store: AppleWatchSignInStore = .shared
    var servers: [Server] = Current.servers.all
    @State private var isScanning = false

    var body: some View {
        // A watch app that knows nothing of this shows no code to scan.
        if !store.states.isEmpty {
            Section {
                ForEach(servers, id: \.identifier) { server in
                    HStack {
                        Text(server.info.name)
                        Spacer()
                        AppleWatchSignInStateLabel(state: store.state(of: server))
                    }
                    .accessibilityElement(children: .combine)
                }
                Button(L10n.Settings.AppleWatch.SignIn.scan) { isScanning = true }
                    .appleWatchSignInFlow(isScanning: $isScanning)
            } header: {
                Text(L10n.Settings.AppleWatch.SignIn.servers)
            } footer: {
                Text(L10n.Settings.AppleWatch.SignIn.scanFooter)
            }
        }
    }
}

#Preview {
    List {
        AppleWatchSignInSection(servers: [ServerFixture.standard])
    }
}
