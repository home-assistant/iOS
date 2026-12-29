import SFSafeSymbols
import Shared
import SwiftUI

/// Stays at the top of the home screen until the watch has its own sign-in everywhere.
struct WatchSignInReminderRow: View {
    /// The servers still to sign in to.
    let pending: [String]
    /// Whether others are done already, so that what is left has to be named.
    let isPartlyDone: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: DesignSystem.Spaces.one) {
                Image(systemSymbol: .applewatch)
                    .accessibilityHidden(true)
                VStack(alignment: .leading) {
                    Text(verbatim: L10n.Watch.SignIn.signIn)
                    Text(
                        verbatim: isPartlyDone
                            ? L10n.Watch.SignIn.Row.remaining(pending.formatted())
                            : L10n.Watch.SignIn.Row.message
                    )
                    .font(.footnote)
                }
                Spacer(minLength: .zero)
            }
            .foregroundStyle(.white)
            .padding(DesignSystem.Spaces.one)
            .background(Color.haPrimary, in: RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.two))
        }
        .buttonStyle(.plain)
        .listRowBackground(Color.clear)
        .listRowInsets(EdgeInsets())
    }
}

#Preview {
    List {
        WatchSignInReminderRow(pending: ["Home"], isPartlyDone: false, action: {})
        WatchSignInReminderRow(pending: ["Beach House"], isPartlyDone: true, action: {})
    }
}
