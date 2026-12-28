import SFSafeSymbols
import Shared
import SwiftUI

/// Takes the place of a server's page when the watch's session there was ended elsewhere.
struct WatchSignInEndedView: View {
    let serverName: String
    let onShowCode: () -> Void

    var body: some View {
        VStack(spacing: DesignSystem.Spaces.one) {
            Image(systemSymbol: .exclamationmarkTriangleFill)
                .font(.title2)
                .foregroundStyle(.orange)
                .accessibilityHidden(true)
            Text(verbatim: L10n.Watch.SignIn.Ended.title(serverName))
                .font(.headline)
            Text(verbatim: L10n.Watch.SignIn.Ended.message)
                .font(.footnote)
                .foregroundStyle(.secondary)
            Button(action: onShowCode) {
                Text(verbatim: L10n.Watch.SignIn.showCode)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal)
    }
}

#Preview {
    WatchSignInEndedView(serverName: "Home", onShowCode: {})
}
