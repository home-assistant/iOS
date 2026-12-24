import SFSafeSymbols
import Shared
import SwiftUI

/// Says that the server can't be reached, in place of a home that was never read or above one that is out
/// of date.
struct WatchHomeDashboardOfflineView: View {
    let onRetry: () -> Void

    var body: some View {
        VStack(spacing: DesignSystem.Spaces.one) {
            Image(systemSymbol: .exclamationmarkCircleFill)
                .foregroundStyle(.orange)
            Text(verbatim: L10n.Watch.Sync.Error.serverUnreachable)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button(action: onRetry) {
                Text(verbatim: L10n.retryLabel)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, DesignSystem.Spaces.one)
    }
}

#Preview {
    ScrollView {
        WatchHomeDashboardOfflineView {}
    }
}
