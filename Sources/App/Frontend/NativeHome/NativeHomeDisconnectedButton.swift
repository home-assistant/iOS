import SFSafeSymbols
import Shared
import SwiftUI

/// Says in the navigation bar that the server is out of reach: an icon beside the page's menu,
/// which opens a note with what that means and a way to reach for the server now.
///
/// Nothing moves when it comes or goes, and the page keeps its menu.
struct NativeHomeDisconnectedButton: View {
    /// What the server is called.
    let serverName: String
    let onRetry: () -> Void
    @State private var isShowingNote = false

    var body: some View {
        Button {
            isShowingNote = true
        } label: {
            Image(systemSymbol: .wifiSlash)
                .foregroundStyle(Color.haWarning)
        }
        .accessibilityLabel(FrontendStrings.uiPanelConfigCloudAccountNotConnected)
        .popover(isPresented: $isShowingNote) {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                Text(FrontendStrings.uiPanelConfigCloudAccountNotConnected)
                    .font(.headline)
                Text(L10n.NativeHome.Connection.Lost.message(serverName))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Button(FrontendStrings.uiPanelConfigZhaAddDevicePageSearchAgain) {
                    isShowingNote = false
                    onRetry()
                }
                .buttonStyle(.borderedProminent)
                .padding(.top, DesignSystem.Spaces.half)
            }
            .padding(DesignSystem.Spaces.two)
            .frame(width: Self.noteWidth, alignment: .leading)
            .presentationCompactAdaptation(.popover)
        }
    }

    private static let noteWidth: CGFloat = 280
}

#Preview {
    NavigationStack {
        Color.clear
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NativeHomeDisconnectedButton(serverName: "Home", onRetry: {})
                }
            }
    }
}
