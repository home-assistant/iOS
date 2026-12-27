import Shared
import SwiftUI

/// Asks someone who already uses the app to sign in on the watch, which they can put off.
struct WatchSignInPromptView: View {
    /// A server the watch was signed out of elsewhere, if that is why it asks.
    let endedServerName: String?
    let onShowCode: () -> Void
    let onNotNow: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: DesignSystem.Spaces.one) {
                Text(verbatim: endedServerName.map(L10n.Watch.SignIn.Ended.title) ?? L10n.Watch.SignIn.Prompt.title)
                    .font(.headline)
                Text(
                    verbatim: endedServerName == nil
                        ? L10n.Watch.SignIn.Prompt.message
                        : L10n.Watch.SignIn.Ended.message
                )
                .font(.footnote)
                .foregroundStyle(.secondary)
                Button(action: onShowCode) {
                    Text(verbatim: L10n.Watch.SignIn.showCode)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                Button(action: onNotNow) {
                    Text(verbatim: L10n.Watch.SignIn.notNow)
                        .frame(maxWidth: .infinity)
                }
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal)
        }
    }
}

#Preview {
    WatchSignInPromptView(endedServerName: nil, onShowCode: {}, onNotNow: {})
}

#Preview("Signed out elsewhere") {
    WatchSignInPromptView(endedServerName: "Home", onShowCode: {}, onNotNow: {})
}
