import SFSafeSymbols
import Shared
import SwiftUI

/// How the watch is signed in to a server.
struct AppleWatchSignInStateLabel: View {
    let state: WatchSignInState
    /// What else there is to say of the server, after how it is signed in to.
    var detail: String?

    var body: some View {
        HStack(spacing: DesignSystem.Spaces.half) {
            switch state {
            case .own:
                Image(systemSymbol: .checkmarkCircleFill)
                    .foregroundStyle(.green)
                    .accessibilityHidden(true)
            case .iPhone:
                EmptyView()
            case .ended, .signedOut, .unknown:
                Image(systemSymbol: .exclamationmarkTriangleFill)
                    .foregroundStyle(.orange)
                    .accessibilityHidden(true)
            }
            Text([title, detail].compactMap { $0 }.joined(separator: " · "))
                .foregroundStyle(.secondary)
        }
    }

    private var title: String {
        switch state {
        case .own: L10n.Settings.AppleWatch.SignIn.State.own
        case .iPhone: L10n.Settings.AppleWatch.SignIn.State.iphone
        case .ended, .signedOut, .unknown: L10n.Settings.AppleWatch.SignIn.State.signedOut
        }
    }
}

#Preview {
    List {
        AppleWatchSignInStateLabel(state: .own)
        AppleWatchSignInStateLabel(state: .iPhone)
        AppleWatchSignInStateLabel(state: .signedOut)
    }
}
