import SFSafeSymbols
import Shared
import SwiftUI

/// A server and how the watch is signed in to it.
struct WatchSignInServerRow: View {
    let name: String
    let state: WatchSignInState
    /// Whether the iPhone is at it, and the next step is there.
    var isWaitingForPhone = false

    var body: some View {
        Label {
            VStack(alignment: .leading) {
                Text(verbatim: name)
                Text(verbatim: detail)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        } icon: {
            Image(systemSymbol: symbol)
                .foregroundStyle(color)
        }
    }

    private var detail: String {
        switch state {
        case .own: return L10n.Watch.SignIn.State.own
        case _ where isWaitingForPhone: return L10n.Watch.SignIn.State.continueOnIphone
        case .iPhone: return L10n.Watch.SignIn.State.iphone
        case .ended, .signedOut, .unknown: return L10n.Watch.SignIn.State.signedOut
        }
    }

    private var symbol: SFSymbol {
        switch state {
        case .own: return .checkmarkCircleFill
        case .iPhone: return .iphone
        case .ended, .signedOut, .unknown: return isWaitingForPhone ? .iphone : .exclamationmarkTriangleFill
        }
    }

    private var color: Color {
        switch state {
        case .own: return .green
        case .iPhone: return .secondary
        case .ended, .signedOut, .unknown: return isWaitingForPhone ? .secondary : .orange
        }
    }
}

#Preview {
    List {
        WatchSignInServerRow(name: "Home", state: .own)
        WatchSignInServerRow(name: "Beach House", state: .iPhone, isWaitingForPhone: true)
        WatchSignInServerRow(name: "Cabin", state: .ended)
    }
}
