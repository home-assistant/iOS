import Shared
import SwiftUI

/// One of the iPhone's servers on the Apple Watch: how the watch is signed in to it, and what it shows of it.
struct AppleWatchServerView: View {
    let server: Server
    @ObservedObject var signIn: AppleWatchSignInStore
    @ObservedObject var settings: AppleWatchServerSettingsStore
    /// See ``PairingCodeScannerView/prepareCamera``.
    var prepareCamera: ((BarcodeScannerCamera) -> Void)?
    @State private var isScanning = false

    var body: some View {
        List {
            Section {
                LabeledContent(L10n.Settings.StatusSection.header) {
                    AppleWatchSignInStateLabel(state: signIn.state(of: server))
                }
                Button(
                    signIn.state(of: server) == .own
                        ? L10n.Settings.ConnectionSection.Reauthenticate.title
                        : L10n.Settings.AppleWatch.SignIn.button
                ) {
                    isScanning = true
                }
                .appleWatchSignInFlow(isScanning: $isScanning, server: server, prepareCamera: prepareCamera)
            } footer: {
                Text(L10n.Settings.AppleWatch.Server.scanFooter)
            }
            Section {
                Toggle(isOn: Binding(
                    get: { settings.settings(for: server).isShown },
                    set: { settings.setShown($0, for: server) }
                )) {
                    VStack(alignment: .leading, spacing: DesignSystem.Spaces.micro) {
                        Text(L10n.Settings.AppleWatch.Server.Show.title)
                        Text(L10n.Settings.AppleWatch.Server.Show.subtitle)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
                if settings.settings(for: server).isShown {
                    Toggle(isOn: Binding(
                        get: { settings.settings(for: server).showsHome },
                        set: { settings.setShowsHome($0, for: server) }
                    )) {
                        VStack(alignment: .leading, spacing: DesignSystem.Spaces.micro) {
                            Text(L10n.Settings.AppleWatch.Server.Home.title)
                            Text(L10n.Settings.AppleWatch.Server.Home.subtitle)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .navigationTitle(server.info.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        AppleWatchServerView(
            server: ServerFixture.standard,
            signIn: .shared,
            settings: AppleWatchServerSettingsStore()
        )
    }
}
