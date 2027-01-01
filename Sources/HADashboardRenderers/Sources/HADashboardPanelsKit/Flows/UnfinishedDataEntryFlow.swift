import HADashboardUIKit

/// The flow to stop when the page that opened it goes away before the flow is done. A page can't
/// tell being left from being covered; what it holds is only freed when it is left.
final class UnfinishedDataEntryFlow {
    /// What stops the flow, `nil` when there is nothing to stop.
    var request: DataEntryFlowServerRequest?
    private let send: (DataEntryFlowServerRequest) async -> Result<HADashboardValue, DashboardPanelError>

    init(send: @escaping (DataEntryFlowServerRequest) async -> Result<HADashboardValue, DashboardPanelError>) {
        self.send = send
    }

    deinit {
        guard let request else {
            return
        }
        let send = send
        Task { @MainActor in
            _ = await send(request)
        }
    }
}
