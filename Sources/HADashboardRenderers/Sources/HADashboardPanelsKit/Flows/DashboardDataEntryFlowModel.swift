import HADashboardUIKit
import SwiftUI

/// Drives one data entry flow as the frontend's `dialog-data-entry-flow` does: starts it, reads
/// its words, sends each step's answer, follows a flow it hands over to, refreshes a step the
/// server is working on when it says it moved on, and stops the flow when it is left before it is
/// done.
@MainActor
public final class DashboardDataEntryFlowModel: ObservableObject {
    /// Where the flow is.
    public enum Phase: Equatable {
        case loading
        case step(DataEntryFlowStep)
        /// The server refused, with what it said, if anything.
        case failed(String?)
    }

    @Published public private(set) var phase: Phase = .loading
    /// What is filled in on the form the flow is on.
    @Published public var data: [String: HADashboardValue] = [:]
    @Published public private(set) var words: DataEntryFlowWords
    /// Whether an answer is on its way, which keeps the form from being sent twice.
    @Published public private(set) var isSending = false
    /// The required fields left empty when the form was sent.
    @Published public private(set) var missingFields: [String] = []
    /// What the server said went wrong with the last answer, when it refused it.
    @Published public private(set) var sendError: String?

    public private(set) var start: DataEntryFlowStart
    private let send: (DataEntryFlowServerRequest) async -> Result<HADashboardValue, DashboardPanelError>
    private var loadedTranslations: Set<String> = []
    /// How many times the server was asked where the flow is: only the last answer says.
    private var answers = 0
    /// Stops the flow when the page goes away without closing it: by the stack's back button, or
    /// with its sheet swiped away.
    private let unfinished: UnfinishedDataEntryFlow

    /// - Parameter send: How the server is asked: the host's `dataEntryFlow(_:)`.
    public init(
        start: DataEntryFlowStart,
        send: @escaping (DataEntryFlowServerRequest) async -> Result<HADashboardValue, DashboardPanelError>
    ) {
        self.start = start
        self.send = send
        self.unfinished = UnfinishedDataEntryFlow(send: send)
        self.words = DataEntryFlowWords(start: start, translations: [:])
    }

    /// The step the flow is on, once there is one.
    public var step: DataEntryFlowStep? {
        if case let .step(step) = phase {
            return step
        }
        return nil
    }

    /// Whether the flow is over: it made what it was for, or stopped.
    public var isDone: Bool {
        step.map { $0.type == .createEntry || $0.type == .abort } ?? false
    }

    /// Starts the flow, or reads the step a running one is on, with its words.
    public func begin() async {
        phase = .loading
        async let translations: Void = loadTranslations(for: start.domain)
        let result = await send(start.firstRequest)
        await translations
        await show(result)
    }

    /// Sends the form as it is filled in, unless a required field is empty.
    public func submit() async {
        guard let step, step.type == .form, !isSending else {
            return
        }
        missingFields = HADashboardFormField.missingRequired(step.dataSchema, in: data)
        guard missingFields.isEmpty else {
            return
        }
        await answer(step, with: .object(data))
    }

    /// Goes where a menu's option leads.
    public func choose(_ option: String) async {
        guard let step, step.type == .menu, !isSending else {
            return
        }
        await answer(step, with: ["next_step_id": .string(option)])
    }

    /// Reads again the step the flow is on: after the server said it moved on, or once the user is
    /// back from an external step's website.
    public func refresh() async {
        guard let step, !isDone else {
            return
        }
        // What an answer on its way comes back with is newer.
        guard !isSending else {
            return
        }
        answers += 1
        let sent = answers
        let result = await send(.fetch(type: start.type, flowId: step.flowId))
        guard sent == answers else {
            return
        }
        await show(result)
    }

    /// Stops the flow on the server when it is left before it is done, as closing the frontend's
    /// dialog does: only a flow this model started. One that was already there (a discovered
    /// device's) stays, to be set up later.
    public func leave() async {
        guard let request = unfinished.request else {
            return
        }
        unfinished.request = nil
        _ = await send(request)
    }

    /// What stops the flow on a step, `nil` when it isn't to be stopped.
    private func stopRequest(on step: DataEntryFlowStep) -> DataEntryFlowServerRequest? {
        if case .resume = start {
            return nil
        }
        guard step.type != .createEntry, step.type != .abort, !step.flowId.isEmpty else {
            return nil
        }
        return .delete(type: start.type, flowId: step.flowId)
    }

    /// Whether an event of the server's (`data_entry_flow_progressed`) is about this flow.
    public func isAbout(_ event: HADashboardValue) -> Bool {
        guard let flowId = step?.flowId else {
            return false
        }
        return (event["data"]?["flow_id"] ?? event["flow_id"])?.stringValue == flowId
    }

    private func answer(_ step: DataEntryFlowStep, with body: HADashboardValue) async {
        isSending = true
        answers += 1
        sendError = nil
        let result = await send(.submit(type: start.type, flowId: step.flowId, data: body))
        isSending = false
        if case let .failure(error) = result {
            sendError = error.message ?? ""
            return
        }
        await show(result)
    }

    private func show(_ result: Result<HADashboardValue, DashboardPanelError>) async {
        let sent = answers
        switch result {
        case let .failure(error):
            phase = .failed(error.message)
        case let .success(value):
            guard let step = DataEntryFlowStep(value) else {
                phase = .failed(nil)
                return
            }
            if let next = step.nextFlow, step.type == .createEntry || step.type == .abort,
               next.type != .unknown {
                // The flow handed over to another, which goes on in its place.
                start = .resume(type: next.type, flowId: next.flowId, handler: step.handler)
                unfinished.request = nil
                words = DataEntryFlowWords(start: start, translations: words.translations)
                await show(send(.fetch(type: next.type, flowId: next.flowId)))
                return
            }
            // Before the words are read: the page may go away meanwhile.
            unfinished.request = stopRequest(on: step)
            await loadTranslations(for: words.domain(of: step))
            guard sent == answers else {
                return
            }
            if step.type == .form, self.step?.stepId != step.stepId || self.step?.flowId != step.flowId {
                data = HADashboardFormField.initialData(for: step.dataSchema)
            }
            missingFields = []
            phase = .step(step)
        }
    }

    /// Reads the words of an integration the flow is said in, once.
    private func loadTranslations(for domain: String) async {
        guard !domain.isEmpty, !loadedTranslations.contains(domain) else {
            return
        }
        loadedTranslations.insert(domain)
        var translations = words.translations
        for category in Set([start.type.translationCategory, .title, .selector]) {
            if case let .success(value) = await send(.translations(category: category, integrations: [domain])) {
                let resources = value["resources"]?.objectValue ?? value.objectValue ?? [:]
                for (key, word) in resources {
                    if let word = word.stringValue {
                        translations[key] = word
                    }
                }
            }
        }
        words = DataEntryFlowWords(start: start, translations: translations)
    }
}
