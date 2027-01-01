import HADashboardUIKit
import SwiftUI

/// A data entry flow, a step at a time, as the frontend's `dialog-data-entry-flow` shows it with
/// its `step-flow-form`, `step-flow-menu`, `step-flow-progress`, `step-flow-external`,
/// `step-flow-create-entry` and `step-flow-abort`: under the system's bar, the step's title in it,
/// its description, its form or its choices, and the button that answers it at the bottom.
///
/// It is shown in a navigation stack of its own, in a sheet, or pushed on one, where the stack's
/// back button takes the place of the close button. Leaving it before the flow is done stops the
/// flow on the server; `onFinish` is told how it ended.
public struct DashboardDataEntryFlowPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @ObservedObject private var host: Host
    @StateObject private var model: DashboardDataEntryFlowModel
    @State private var sources = DashboardSelectorSources()
    private let isPushed: Bool
    @State private var hasFinished = false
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
        let flow = strings.flow
        HAFormPage(spacing: DesignSystem.Spaces.two) {
            switch model.phase {
            case .loading:
                HAFormNote {
                    ProgressView()
                        .frame(maxWidth: .infinity, minHeight: 200)
                }
            case let .failed(message):
                HAFormNote {
                    HAEmptyStateView(
                        icon: .alertCircleOutlineIcon,
                        description: message.flatMap { $0.isEmpty ? nil : $0 } ?? flow.failed
                    ) {}
                }
            case let .step(step):
                stepContent(step)
            }
        }
        .dashboardBottomButtons {
            if let step = model.step, let action = primaryAction(step) {
                Button {
                    action.run()
                } label: {
                    Text(action.title)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.primaryButton)
                .disabled(model.isSending)
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        // A flow that is done has nothing to go back to: the button at the bottom ends it.
        .navigationBarBackButtonHidden(isPushed && model.isDone)
        .toolbar {
            if !isPushed {
                ToolbarItem(placement: .cancellationAction) {
                    // The system's close mark, whether the flow is done or left unfinished.
                    CloseButton(alternativeAction: close)
                        .accessibilityLabel(model.isDone ? flow.close : flow.cancel)
                }
            }
        }
        .interactiveDismissDisabled(model.isSending)
        .environment(\.dashboardSelectorSources, sources)
        .environmentObject(host.context)
        .task {
            await model.begin()
        }
        .task {
            sources = await loadSources()
        }
        .task(id: model.step?.flowId) {
            // A step the server works on, or finishes elsewhere, moves on when it says so.
            for await event in host.events(ofType: "data_entry_flow_progressed") where model.isAbout(event) {
                await model.refresh()
            }
        }
        .onDisappear {
            // Its sheet was swiped away once the flow was done, which made something all the same.
            if !isPushed, model.isDone {
                finish(model.step)
            }
        }
        .onChange(of: scenePhase) { phase in
            if phase == .active, model.step?.type == .external || model.step?.type == .progress {
                Task { await model.refresh() }
            }
        }
    }

    private var title: String {
        let flow = strings.flow
        guard let step = model.step else {
            if case .failed = model.phase {
                return flow.error
            }
            return ""
        }
        switch step.type {
        case .createEntry:
            return flow.success
        case .abort:
            return flow.aborted
        case .external:
            return model.words.title(of: step) ?? flow.openWebsite
        case .form, .menu, .progress, .unknown:
            if let title = model.words.title(of: step) {
                return title
            }
            switch model.start.type {
            case .optionsFlow: return flow.optionsTitle
            case .repairFlow: return flow.repairTitle
            default: return model.words.domain(of: step)
            }
        }
    }

    private struct PrimaryAction {
        let title: String
        let run: () -> Void
    }

    private func primaryAction(_ step: DataEntryFlowStep) -> PrimaryAction? {
        let flow = strings.flow
        switch step.type {
        case .form:
            let title = model.words.submit(of: step) ?? (step.lastStep == false ? flow.next : flow.submit)
            return PrimaryAction(title: title) { Task { await model.submit() } }
        case .external:
            guard let url = step.url else {
                return nil
            }
            return PrimaryAction(title: flow.openWebsite) { openURL(url) }
        case .createEntry:
            return PrimaryAction(title: flow.finish) { close() }
        case .abort:
            return PrimaryAction(title: flow.close) { close() }
        case .menu, .progress, .unknown:
            return nil
        }
    }

    // The one switch from a step's type to what it shows.
    // swiftlint:disable:next function_body_length
    @ViewBuilder
    private func stepContent(_ step: DataEntryFlowStep) -> some View {
        let words = model.words
        let flow = strings.flow
        switch step.type {
        case .form:
            if let description = words.description(of: step) {
                HAFormNote {
                    HAMarkdownText(description)
                }
            }
            if let base = step.errors["base"] {
                Section {
                    HAAlertView(words.error(base, in: step), alertType: .error)
                }
            }
            if let error = model.sendError {
                Section {
                    HAAlertView(error.isEmpty ? flow.failed : error, alertType: .error)
                }
            }
            if !model.missingFields.isEmpty {
                Section {
                    HAAlertView(flow.requiredFieldsMissing, alertType: .error)
                }
            }
            DashboardFormView(
                fields: step.dataSchema,
                data: $model.data,
                errors: step.errors.filter { $0.key != "base" },
                isDisabled: model.isSending,
                label: { field, section in words.label(of: field, section: section, in: step) },
                helper: { field, section in words.helper(of: field, section: section, in: step) },
                error: { words.error($0, in: step) },
                localize: { words.selectorWord($0, in: step) }
            )
            if step.preview != nil {
                HAInputHelperText(flow.previewUnavailable)
            }
        case .menu:
            if let description = words.description(of: step) {
                HAFormNote {
                    HAMarkdownText(description)
                }
            }
            if let error = model.sendError {
                Section {
                    HAAlertView(error.isEmpty ? flow.failed : error, alertType: .error)
                }
            }
            let options = step.sortsMenu
                ? step.menuOptions.sorted {
                    words.menuOption($0, in: step).localizedStandardCompare(words.menuOption($1, in: step))
                        == .orderedAscending
                }
                : step.menuOptions
            HAGroupedList {
                ForEach(options, id: \.self) { option in
                    HAListItemButton(isDisabled: model.isSending) {
                        Task { await model.choose(option) }
                    } content: {
                        HAListItemText(
                            headline: words.menuOption(option, in: step),
                            supportingText: words.menuOptionDescription(option, in: step),
                            wrapsSupportingText: true
                        )
                    } start: {
                        EmptyView()
                    } end: {
                        EmptyView()
                    }
                }
            }
        case .progress:
            HAFormNote {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, DesignSystem.Spaces.three)
            }
            if let description = words.progressDescription(of: step) ?? words.description(of: step) {
                HAFormNote {
                    HAMarkdownText(description)
                }
            }
        case .external:
            HAFormNote(flow.externalDescription)
            if let description = words.description(of: step) {
                HAFormNote {
                    HAMarkdownText(description)
                }
            }
        case .createEntry:
            HAFormNote {
                MaterialDesignIconsImage(icon: .checkCircleIcon, size: 56)
                    .foregroundStyle(Color.haSuccessColor)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, DesignSystem.Spaces.two)
            }
            HAFormNote {
                HAMarkdownText(words.createEntryDescription(of: step) ?? createdText(step))
            }
        case .abort:
            HAFormNote {
                HAMarkdownText(words.abortReason(of: step) ?? step.reason ?? flow.failed)
            }
        case .unknown:
            HAFormNote {
                HAEmptyStateView(icon: .alertCircleOutlineIcon, description: flow.failed) {}
            }
        }
    }

    /// What the frontend says once a flow made what it was for, when the integration says
    /// nothing.
    private func createdText(_ step: DataEntryFlowStep) -> String {
        let flow = strings.flow
        switch model.start.type {
        case .optionsFlow: return flow.optionsSaved
        case .repairFlow: return flow.repaired
        default: return String(format: flow.createdConfig, step.title ?? model.words.domain(of: step))
        }
    }

    private func close() {
        let ended = model.isDone ? model.step : nil
        Task { await model.leave() }
        finish(ended)
        dismiss()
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
