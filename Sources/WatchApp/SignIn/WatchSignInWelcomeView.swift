import SFSafeSymbols
import Shared
import SwiftUI

/// The first thing a watch shows that is signed in to no server.
struct WatchSignInWelcomeView: View {
    /// Called when the person is done, with at least one server signed in to.
    let onDone: () -> Void

    @ObservedObject private var status = WatchSignInStatus.shared
    @State private var isShowingCode = false
    @State private var isShowingSettings = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: DesignSystem.Spaces.one) {
                    Image(.roundLogo)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 48)
                        .accessibilityHidden(true)
                    if let ended = status.ended.first {
                        Text(verbatim: L10n.Watch.SignIn.Ended.title(ended.info.name))
                            .font(.headline)
                        Text(verbatim: L10n.Watch.SignIn.Ended.message)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    } else {
                        Text(verbatim: "Home Assistant")
                            .font(.headline)
                        Text(verbatim: L10n.Watch.SignIn.Welcome.message)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    Button {
                        isShowingCode = true
                    } label: {
                        Text(verbatim: L10n.Watch.SignIn.showCode)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    Button {
                        isShowingSettings = true
                    } label: {
                        Label(L10n.Watch.Settings.title, systemSymbol: .gearshapeFill)
                            .frame(maxWidth: .infinity)
                    }
                }
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            }
            .sheet(isPresented: $isShowingSettings) {
                WatchSettingsView()
            }
            .onAppear {
                openRequestedSettings()
            }
            .onReceive(NotificationCenter.default.publisher(for: WatchSettingsLaunch.launchNotification)) { _ in
                openRequestedSettings()
            }
            .navigationDestination(isPresented: $isShowingCode) {
                WatchSignInView {
                    isShowingCode = false
                    onDone()
                }
            }
        }
    }

    /// The "Open app settings" App Intent, which the home screen takes care of otherwise.
    private func openRequestedSettings() {
        guard WatchSettingsLaunch.pendingLaunch else { return }
        WatchSettingsLaunch.pendingLaunch = false
        isShowingSettings = true
    }
}

#Preview {
    WatchSignInWelcomeView(onDone: {})
}
