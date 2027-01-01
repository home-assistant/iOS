import HADashboardUIKit
import SwiftUI

/// A data entry flow, a step at a time, as the frontend's `dialog-data-entry-flow` shows it with
/// its `step-flow-form`, `step-flow-menu`, `step-flow-progress`, `step-flow-external`,
/// `step-flow-create-entry` and `step-flow-abort`: under the system's bar, the step's title in it,
/// its description, its form or its choices, and the button that answers it at the bottom.
///
/// It is shown in a navigation stack of its own, in a sheet, or pushed on one, where the stack's
/// back button takes the place of the close button. Each step is pushed over the one before it
/// (``DashboardDataEntryFlowStepPage``). Leaving the flow before it is done stops it on the server;
/// `onFinish` is told how it ended.
public struct DashboardDataEntryFlowPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    @StateObject private var model: DashboardDataEntryFlowModel
    private let isPushed: Bool
    @State private var hasFinished = false
    @StateObject private var exit = StepsExit()
    private let onFinish: (DataEntryFlowStep?) -> Void

    /// - Parameters:
    ///   - isPushed: Whether the page is pushed on a stack, whose back button then leaves it.
    ///   - onFinish: Called once the page is closed, with the step the flow ended on when it is
    ///     done (`create_entry` or `abort`), `nil` when it was closed before. Going back from an
    ///     unfinished flow doesn't call it.
    public init(
        host: Host,
        start: DataEntryFlowStart,
        isPushed: Bool = false,
        onFinish: @escaping (DataEntryFlowStep?) -> Void = { _ in }
    ) {
        self.host = host
        self.isPushed = isPushed
        _model = StateObject(wrappedValue: DashboardDataEntryFlowModel(start: start) { request in
            await host.dataEntryFlow(request)
        })
        self.onFinish = onFinish
    }

    /// A page driven by a model of the caller's, for previews and tests.
    init(host: Host, model: DashboardDataEntryFlowModel, isPushed: Bool = false) {
        self.host = host
        self.isPushed = isPushed
        _model = StateObject(wrappedValue: model)
        self.onFinish = { _ in }
    }

    public var body: some View {
        PushedSteps(model: model, count: { $0.pages.count }, onBack: { $0.goBack(to: $1) }) { index in
            if index == 0 {
                page(at: index)
            } else {
                // What surrounds the flow is not around a page pushed on its stack.
                page(at: index)
                    .modifier(host.surroundings())
            }
        }
        .stepsExit(exit)
        .interactiveDismissDisabled(model.isSending)
        .task {
            model.follow(host.events(ofType: "data_entry_flow_progressed"))
            await model.begin()
        }
        .task {
            model.sources = await loadSources()
        }
    }

    private func page(at index: Int) -> some View {
        DashboardDataEntryFlowStepPage(
            host: host,
            model: model,
            index: index,
            isFlowPushed: isPushed,
            close: close,
            finish: finish
        )
    }

    /// Leaves the flow as a whole, whichever step it is on.
    private func close() {
        let ended = model.isDone ? model.step : nil
        Task { await model.leave() }
        finish(ended)
        exit.leave(isPushed: isPushed, or: dismiss)
    }

    /// Says once how the flow ended.
    private func finish(_ step: DataEntryFlowStep?) {
        guard !hasFinished else {
            return
        }
        hasFinished = true
        onFinish(step)
    }

    /// The labels and entries the form's fields offer.
    private func loadSources() async -> DashboardSelectorSources {
        async let labels = host.config(.labels)
        async let entries = host.config(.configEntries(types: []))
        var sources = DashboardSelectorSources()
        if case let .success(value) = await labels {
            sources.labels = ConfigLabel.list(from: value)
        }
        if case let .success(value) = await entries {
            sources.configEntries = ConfigEntry.list(from: value)
        }
        return sources
    }
}

#Preview {
    NavigationStack {
        DashboardDataEntryFlowPage(
            host: DashboardPanelsPreviewHost(),
            start: .config(handler: "mqtt")
        )
    }
}
