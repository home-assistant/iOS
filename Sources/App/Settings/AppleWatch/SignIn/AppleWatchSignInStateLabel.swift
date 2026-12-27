import SFSafeSymbols
import Shared
import SwiftUI

/// How the watch is signed in to a server, at the end of its row.
struct AppleWatchSignInStateLabel: View {
    let state: WatchSignInState

    var body: some View {
        Group {
            switch state {
            case .own:
                Label {
                    Text(L10n.Settings.AppleWatch.SignIn.State.own)
                } icon: {
                    Image(systemSymbol: .checkmarkCircleFill)
                        .foregroundStyle(.green)
                }
                .labelStyle(.titleAndIcon)
            case .iPhone:
                Text(L10n.Settings.AppleWatch.SignIn.State.iphone)
            case .ended, .signedOut, .unknown:
                Text(L10n.Settings.AppleWatch.SignIn.State.signedOut)
            }
        }
        .foregroundStyle(.secondary)
    }
}

#Preview {
    List {
        AppleWatchSignInStateLabel(state: .own)
        AppleWatchSignInStateLabel(state: .iPhone)
        AppleWatchSignInStateLabel(state: .signedOut)
    }
}
