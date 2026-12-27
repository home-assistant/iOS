import SFSafeSymbols
import Shared
import SwiftUI

/// Says over the tab bar that the server is out of reach, where a player keeps its controls: what
/// happened, and a way to reach for the server now. Beside a tab bar that has made itself small
/// there is only room for the first of the two.
///
/// "Try again" is felt, and turns the bar into its reaching stage: the sign that the server is
/// away becomes arrows going round, the words say it is being reached, and the button makes way
/// until the try is over. A server that answers takes the bar away; one that does not brings it
/// back as it was.
@available(iOS 26.0, *)
struct NativeHomeDisconnectedAccessory: View {
    /// What the server is called.
    let serverName: String
    /// Reaches for the server, and returns when the try is over.
    let onRetry: () async -> Void
    @Environment(\.tabViewBottomAccessoryPlacement) private var placement
    @State private var isRetrying = false
    /// Counts the taps on "Try again", each of which is felt.
    @State private var retries = 0

    var body: some View {
        HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
            Image(systemSymbol: isRetrying ? .arrowTriangle2Circlepath : .wifiSlash)
                .foregroundStyle(isRetrying ? Color.haPrimary : Color.haWarning)
                .contentTransition(.symbolEffect(.replace))
                .symbolEffect(.rotate, options: .repeat(.continuous), isActive: isRetrying)
                .frame(width: Self.symbolWidth)
            VStack(alignment: .leading, spacing: 0) {
                Text(
                    isRetrying ? L10n.NativeHome.Connection.Lost.retrying : FrontendStrings
                        .uiPanelConfigCloudAccountNotConnected
                )
                .font(.subheadline.weight(.semibold))
                .contentTransition(.interpolate)
                if placement != .inline {
                    Text(L10n.NativeHome.Connection.Lost.reconnecting(serverName))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .lineLimit(1)
            Spacer(minLength: DesignSystem.Spaces.one)
            if placement != .inline, !isRetrying {
                Button(FrontendStrings.uiPanelConfigZhaAddDevicePageSearchAgain, action: retry)
                    .font(.subheadline.weight(.semibold))
                    .transition(.opacity.combined(with: .scale(scale: 0.8)))
            }
        }
        .padding(.horizontal, DesignSystem.Spaces.two)
        .sensoryFeedback(.impact(weight: .medium), trigger: retries)
        .accessibilityElement(children: .contain)
    }

    private func retry() {
        retries += 1
        withAnimation(Self.stageAnimation) {
            isRetrying = true
        }
        let attempt = retries
        Task {
            // The stage stays long enough to be seen, however fast the server says no.
            async let shown: Void? = try? Task.sleep(for: Self.minimumStage)
            await onRetry()
            _ = await shown
            endStage(of: attempt)
        }
        Task {
            // And no longer than a while: a server that is away may never answer the try at all.
            try? await Task.sleep(for: Self.maximumStage)
            endStage(of: attempt)
        }
    }

    private func endStage(of attempt: Int) {
        guard isRetrying, attempt == retries else {
            return
        }
        withAnimation(Self.stageAnimation) {
            isRetrying = false
        }
    }

    private static let symbolWidth: CGFloat = 24
    private static let stageAnimation: Animation = .smooth(duration: 0.35)
    private static let minimumStage: Duration = .seconds(1.5)
    private static let maximumStage: Duration = .seconds(6)
}

@available(iOS 26.0, *)
#Preview {
    TabView {
        Tab("Home", systemImage: "house") {
            Color.clear
        }
    }
    .tabViewBottomAccessory {
        NativeHomeDisconnectedAccessory(serverName: "Home") {
            try? await Task.sleep(for: .seconds(2))
        }
    }
}
