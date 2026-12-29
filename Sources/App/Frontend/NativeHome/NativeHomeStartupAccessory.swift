import HADashboardPanelsKit
import SFSafeSymbols
import Shared
import SwiftUI

/// Says over the tab bar how the server's startup is going: that it is starting, with the step it
/// is in and how many integrations are set up where the server tells, and then, for a moment, that
/// it has started. An administrator can open the startup's details from it, as from the
/// frontend's toast.
///
/// The frontend puts a card that says to wait where the home dashboard would be. The app keeps
/// the dashboard.
@available(iOS 26.0, *)
struct NativeHomeStartupAccessory: View {
    let notice: StartupNotice
    /// How far the startup has come, as the server last told.
    let progress: StartupProgressView
    let strings: DashboardStartupStrings
    /// Opens the startup's details; `nil` for whoever is not offered them.
    let onDetails: (() -> Void)?
    @Environment(\.tabViewBottomAccessoryPlacement) private var placement

    var body: some View {
        HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
            symbol
                .frame(width: Self.symbolWidth)
            VStack(alignment: .leading, spacing: 0) {
                Text(strings.notice(notice).message)
                    .font(.subheadline.weight(.semibold))
                if placement != .inline, let detail {
                    Text(detail)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .contentTransition(.interpolate)
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(Self.minimumTextScale)
            Spacer(minLength: 0)
            if placement != .inline, let onDetails {
                Button(strings.noticeDetails, action: onDetails)
                    .font(.subheadline.weight(.semibold))
            }
        }
        .padding(.horizontal, DesignSystem.Spaces.two)
        .animation(.smooth(duration: 0.3), value: detail)
        .accessibilityElement(children: .contain)
    }

    @ViewBuilder private var symbol: some View {
        switch notice {
        case .starting:
            Image(systemSymbol: .hourglass)
                .foregroundStyle(Color.haPrimary)
                .symbolEffect(.pulse, options: .repeat(.continuous))
        case let .started(issues):
            Image(systemSymbol: issues > 0 ? .exclamationmarkTriangleFill : .checkmarkCircleFill)
                .foregroundStyle(issues > 0 ? Color.haWarning : Color.haSuccessColor)
        }
    }

    /// The line under what is said while the server starts: how far it has come where it tells,
    /// otherwise that some features may not be there yet.
    private var detail: String? {
        guard notice == .starting else {
            return nil
        }
        return Self.detail(of: progress, strings: strings)
    }

    /// How far a startup has come, in a line short enough for the bar: how many integrations are
    /// set up while they are being set up, the step's name in the others, and for a server that
    /// tells nothing of it, that some features may not be there yet.
    static func detail(of progress: StartupProgressView, strings: DashboardStartupStrings) -> String {
        guard progress.elapsed != nil || progress.total != nil else {
            return strings.startingSecondary
        }
        if progress.phase == .setup, let total = progress.total, total > 0 {
            return strings.integrations(progress.done, total)
        }
        return strings.phase(progress.phase)
    }

    private static let symbolWidth: CGFloat = 24
    private static let minimumTextScale: CGFloat = 0.85
}

@available(iOS 26.0, *)
#Preview {
    TabView {
        Tab("Home", systemImage: "house") {
            Color.clear
        }
    }
    .tabViewBottomAccessory {
        NativeHomeStartupAccessory(
            notice: .starting,
            progress: StartupProgressView(progress: nil, coreState: .notRunning),
            strings: DashboardStartupStrings(),
            onDetails: {}
        )
    }
}
