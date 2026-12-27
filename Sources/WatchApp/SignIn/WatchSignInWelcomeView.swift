import Shared
import SwiftUI

/// The first thing a watch shows that is signed in to no server.
struct WatchSignInWelcomeView: View {
    /// Called when the person is done, with at least one server signed in to.
    let onDone: () -> Void

    @ObservedObject private var status = WatchSignInStatus.shared
    @State private var isShowingCode = false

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
                }
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            }
            .navigationDestination(isPresented: $isShowingCode) {
                WatchSignInView {
                    isShowingCode = false
                    onDone()
                }
            }
        }
    }
}

#Preview {
    WatchSignInWelcomeView(onDone: {})
}
