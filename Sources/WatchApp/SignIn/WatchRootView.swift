import Shared
import SwiftUI

/// The home screen, or the sign-in for a watch that is signed in to nothing.
struct WatchRootView: View {
    @ObservedObject private var status = WatchSignInStatus.shared
    /// Stays on through the first server signed in to, as there may be more.
    @State private var isSigningIn = !WatchSignInStatus.shared.isUsable

    var body: some View {
        Group {
            if isSigningIn || !status.isUsable {
                WatchSignInWelcomeView { isSigningIn = !status.isUsable }
                    .onAppear { isSigningIn = true }
            } else {
                WatchHomeView()
            }
        }
    }
}

#Preview {
    WatchRootView()
}
