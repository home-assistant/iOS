import HADashboardUIKit
import SwiftUI

/// A step of a data entry flow, as a page of its own (``DashboardDataEntryFlowPage``): under the
/// system's bar, the step's title in it, its description, its form or its choices, and the button that
/// answers it at the bottom.
///
/// The first step has the flow's own way out. The ones after it go back to the step before; where that
/// cannot be answered again the way out is the close button, and a flow that is done is ended by the
/// button at the bottom.
struct DashboardDataEntryFlowStepPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @ObservedObject var host: Host
    @ObservedObject var model: DashboardDataEntryFlowModel
    /// The step's place among the flow's pages.
    let index: Int
    /// Whether the flow was pushed on a stack, whose back button then leaves its first step.
    let isFlowPushed: Bool
    /// Leaves the flow.
    let close: () -> Void
    /// Told how the flow ended, when it goes away on its own.
    let finish: (DataEntryFlowStep?) -> Void

    private var page: DashboardDataEntryFlowModel.Page { model.page(at: index) }

    /// Whether the flow is on this page, and not on one pushed over it.
    private var isTop: Bool { index == model.pages.count - 1 }

    private var isDone: Bool {
        page.step.map { $0.type == .createEntry || $0.type == .abort } ?? false
    }

    private var hasBackButton: Bool {
        index == 0 ? isFlowPushed && !isDone : model.canGoBack(from: index)
    }

    /// A flow that is done on a stack is ended by the button at the bottom alone.
    private var hasCloseButton: Bool {
        !hasBackButton && !(isFlowPushed && isDone)
    }

    var body: some View {
        let flow = strings.flow
        HAFormPage(spacing: DesignSystem.Spaces.two) {
            switch page.phase {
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
            if let step = page.step, let action = primaryAction(step) {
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
        .navigationBarBackButtonHidden(!hasBackButton)
        .toolbar {
            if hasCloseButton {
                ToolbarItem(placement: .cancellationAction) {
                    // The system's close mark, whether the flow is done or left unfinished.
                    CloseButton(alternativeAction: close)
                        .accessibilityLabel(isDone ? flow.close : flow.cancel)
                }
            }
        }
        .interactiveDismissDisabled(model.isSending)
        .environment(\.dashboardSelectorSources, model.sources)
        .environmentObject(host.context)
        .onDisappear {
            // Its sheet was swiped away once the flow was done, which made something all the same.
            if !isFlowPushed, isTop, isDone {
                finish(page.step)
            }
        }
        .onChange(of: scenePhase) { phase in
            if phase == .active, isTop, page.step?.type == .external || page.step?.type == .progress {
                Task { await model.refresh() }
            }
        }
    }

    private var title: String {
        let flow = strings.flow
        guard let step = page.step else {
            if case .failed = page.phase {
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
            if let error = page.sendError {
                Section {
                    HAAlertView(error.isEmpty ? flow.failed : error, alertType: .error)
                }
            }
            if !page.missingFields.isEmpty {
                Section {
                    HAAlertView(flow.requiredFieldsMissing, alertType: .error)
                }
            }
            DashboardFormView(
                fields: step.dataSchema,
                data: Binding(get: { page.data }, set: { model.setData($0, at: index) }),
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
            if let error = page.sendError {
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
}

#Preview {
    let host = DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context)
    return NavigationStack {
        DashboardDataEntryFlowPage(host: host, start: .config(handler: "mqtt"))
    }
    .environmentObject(host.context)
}
