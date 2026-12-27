import Shared
import SwiftUI

/// What the app's own pages say, above everything, while the server is out of reach: that what is
/// drawn is what it last said, and a way to reach for it now.
///
/// It stands where the web frontend's stand-by screen has its error: the pages stay on screen,
/// with what they last showed, rather than making way for a screen that says nothing else.
struct NativeHomeConnectionBanner: View {
    /// What the server is called.
    let serverName: String
    let onRetry: () -> Void

    var body: some View {
        HAAlertView(alertType: .warning) {
            Text(L10n.NativeHome.Connection.disconnected(serverName))
        } action: {
            Button(FrontendStrings.uiPanelConfigZhaAddDevicePageSearchAgain, action: onRetry)
                .buttonStyle(.bordered)
                .tint(.haWarning)
        }
        .padding(.horizontal, DesignSystem.Spaces.two)
        .padding(.vertical, DesignSystem.Spaces.one)
        .frame(maxWidth: .infinity)
        // What scrolls under the bars does not show through.
        .background(FrontendColors.primaryBackgroundColor.color.ignoresSafeArea(edges: .top))
    }
}

#Preview {
    NativeHomeConnectionBanner(serverName: "Home", onRetry: {})
}
