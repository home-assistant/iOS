import HADashboardUIKit
import SwiftUI

/// The question the frontend asks over everything once Home Assistant has restarted on new HTTP
/// server settings (`dialog-http-pending-config`): keep them, or revert. It lists what changed,
/// counts down to the moment the server reverts by itself, and once that moment has passed says
/// so and can only be closed.
///
/// It is a sheet's content, in a navigation stack of its own, and must not be dismissed any other
/// way than by its buttons (`interactiveDismissDisabled`): a trial left unanswered is rolled
/// back. The frontend asks administrators only, as soon as it connects
/// (`checkHttpPendingConfig`, when ``HTTPConfigState/needsConfirmation``); the network page asks
/// when it is opened.
public struct DashboardHTTPPendingConfigView<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Environment(\.dashboardPanelNow) private var fixedNow
    @ObservedObject private var host: Host
    private let state: HTTPConfigState
    private let onResolved: () -> Void
    @State private var busy: Action?
    @State private var error: String?

    private enum Action {
        case confirm
        case revert
    }

    /// - Parameter onResolved: Called once the user confirmed, reverted, or closed what the
    ///   server reverted: the sheet is then taken down.
    public init(host: Host, state: HTTPConfigState, onResolved: @escaping () -> Void) {
        self.host = host
        self.state = state
        self.onResolved = onResolved
    }

    private var strings: SystemPagesMachineStrings {
        pagesStrings.machine
    }

    /// Whether a failure is the connection dropping as the server restarts, which is what a
    /// confirmation or a revert that races the restart ends with: the host says it with the code
    /// `connection_lost`, or the WebSocket library's own `3`.
    static func isConnectionLost(_ failure: SystemPagesServerError) -> Bool {
        failure.code == "connection_lost" || failure.code == "3"
    }

    public var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            content(now: fixedNow ?? timeline.date)
        }
        .navigationTitle(strings.httpPendingTitle)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func content(now: Date) -> some View {
        let remaining = state.revertAt.map { max(0, Int($0.timeIntervalSince(now).rounded(.up))) }
        let isReverted = remaining == 0
        return ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                if isReverted {
                    HAAlertView(strings.httpPendingReverted, alertType: .info)
                } else {
                    Text(strings.httpPendingDescription)
                    if let remaining {
                        Text(strings.httpPendingAutoRevert(String(format: "%d:%02d", remaining / 60, remaining % 60)))
                            .haFont(.body.weight(.semibold))
                            .monospacedDigit()
                    }
                }
                let changes = state.changedFields
                if !changes.isEmpty {
                    Text(strings.httpPendingChangesLabel)
                        .haFont(.headline)
                    HAGroupedList {
                        ForEach(changes, id: \.self) { field in
                            HAListItemValue(label: strings.httpFieldLabel(field.rawValue)) {
                                Text(
                                    "\(strings.httpValue(state.stable[field.rawValue], of: field)) → "
                                        + strings.httpValue(state.pending?[field.rawValue], of: field)
                                )
                            }
                        }
                    }
                }
                if let error {
                    HAAlertView(error, alertType: .error)
                }
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .dashboardBottomButtons {
            HStack(spacing: DesignSystem.Spaces.two) {
                if isReverted {
                    Button {
                        onResolved()
                    } label: {
                        Text(strings.httpPendingClose)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.primaryButton)
                } else {
                    Button {
                        Task {
                            await revert()
                        }
                    } label: {
                        label(strings.httpPendingRevert, isBusy: busy == .revert)
                    }
                    .buttonStyle(.secondaryButton)
                    .disabled(busy != nil)
                    Button {
                        Task {
                            await confirm()
                        }
                    } label: {
                        label(strings.httpPendingConfirm, isBusy: busy == .confirm)
                    }
                    .buttonStyle(.primaryButton)
                    .disabled(busy != nil)
                }
            }
        }
    }

    private func label(_ title: String, isBusy: Bool) -> some View {
        HStack(spacing: 8) {
            if isBusy {
                ProgressView()
            }
            Text(title)
        }
        .frame(maxWidth: .infinity)
    }

    /// `http/config/promote`: the settings on trial are kept.
    private func confirm() async {
        guard busy == nil else {
            return
        }
        busy = .confirm
        error = nil
        switch await host.systemPages(.promoteHTTPConfig) {
        case .success:
            onResolved()
        case let .failure(failure):
            // Confirmed just as the server reverts: the restart is what is seen next.
            if Self.isConnectionLost(failure) {
                onResolved()
                return
            }
            error = strings.httpPendingConfirmError(failure.message ?? "")
            busy = nil
        }
    }

    /// `http/config/configure` with no settings: the ones on trial are dropped, and Home
    /// Assistant restarts on the kept ones.
    private func revert() async {
        guard busy == nil else {
            return
        }
        busy = .revert
        error = nil
        switch await host.systemPages(.saveHTTPConfig(nil)) {
        case .success:
            onResolved()
        case let .failure(failure):
            if Self.isConnectionLost(failure) {
                onResolved()
                return
            }
            error = strings.httpPendingRevertError(failure.message ?? "")
            busy = nil
        }
    }
}

#Preview {
    NavigationStack {
        DashboardHTTPPendingConfigView(
            host: SystemPagesMachineFixtures.host(),
            state: SystemPagesMachineFixtures.httpOnTrial,
            onResolved: {}
        )
    }
}
