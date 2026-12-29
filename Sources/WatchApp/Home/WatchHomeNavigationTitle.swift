import SFSafeSymbols
import Shared
import SwiftUI

/// What the watch home screen has under the clock while there is something to say: how far the sync is, or
/// that the iPhone can't be reached.
struct WatchHomeNavigationTitle: View {
    @ObservedObject var viewModel: WatchHomeViewModel
    let iPhoneNotReachable: Bool

    private static let spinnerScale: CGFloat = 0.7

    var body: some View {
        if viewModel.isLoading {
            // Only the count fits between the buttons: what else the status says is cut in most languages.
            if viewModel.syncProgress != nil, let status = viewModel.loadingStatus {
                Text(verbatim: status)
                    .font(.caption2)
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            } else {
                ProgressView()
                    .progressViewStyle(.circular)
                    // Its own size reaches the clock.
                    .scaleEffect(Self.spinnerScale, anchor: .bottom)
                    .accessibilityLabel(Text(verbatim: viewModel.loadingStatus ?? L10n.Watch.Home.Sync.syncing))
            }
        } else if iPhoneNotReachable {
            Image(systemSymbol: .iphoneSlash)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }
}

#if DEBUG
#Preview("Syncing") {
    let viewModel = WatchHomeViewModel()
    viewModel.isLoading = true
    viewModel.syncProgress = 0.4
    viewModel.loadingStatus = L10n.Watch.Sync.progress(4, 10)
    return WatchHomeNavigationTitle(viewModel: viewModel, iPhoneNotReachable: false)
}

#Preview("iPhone not reachable") {
    WatchHomeNavigationTitle(viewModel: .init(), iPhoneNotReachable: true)
}
#endif
