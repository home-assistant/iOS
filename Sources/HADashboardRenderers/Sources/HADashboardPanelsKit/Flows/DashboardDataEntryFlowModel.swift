import HADashboardUIKit
import SwiftUI

/// Drives one data entry flow as the frontend's `dialog-data-entry-flow` does: starts it, reads
/// its words, sends each step's answer, follows a flow it hands over to, refreshes a step the
/// server is working on when it says it moved on, and stops the flow when it is left before it is
/// done.
///
/// The steps are pages, one over another. The server only goes forward: a user who went back answers a
/// step it is past, so the flow is then started again and given the answers to the steps before.
@MainActor
public final class DashboardDataEntryFlowModel: ObservableObject {
    /// Where the flow is.
    public enum Phase: Equatable {
        case loading
        case step(DataEntryFlowStep)
        /// The server refused, with what it said, if anything.
        case failed(String?)
    }

    /// A step with what the user did on it.
    public struct Page: Equatable {
        public fileprivate(set) var phase: Phase = .loading
        /// What is filled in on the form.
        public var data: [String: HADashboardValue] = [:]
        /// The required fields left empty when the form was sent.
        public fileprivate(set) var missingFields: [String] = []
        /// What the server said went wrong with the answer, when it refused it.
        public fileprivate(set) var sendError: String?
        /// What the step was answered with.
        fileprivate var answer: HADashboardValue?

        /// The step the page shows, once there is one.
        public var step: DataEntryFlowStep? {
            if case let .step(step) = phase {
                return step
            }
            return nil
        }
    }

    /// The pages, the one the flow is on last.
    @Published public private(set) var pages = [Page()]
    @Published public private(set) var words: DataEntryFlowWords
    /// Whether an answer is on its way, which keeps the form from being sent twice.
    @Published public private(set) var isSending = false
    /// What the forms' fields offer besides what the server sends with them.
    @Published public var sources = DashboardSelectorSources()

    public private(set) var start: DataEntryFlowStart
    private let send: (DataEntryFlowServerRequest) async -> Result<HADashboardValue, DashboardPanelError>
    private var loadedTranslations: Set<String> = []
    private var hasBegun = false
    /// How many times the server was asked where the flow is: only the last answer says.
    private var answers = 0
    /// Whether the answers given so far can be given again to a flow that is started again.
    private var isRepeatable: Bool
    /// Whether the user went back, and the server's flow is past the page that is shown.
    private var isBehind = false
    /// The pages the user went back from, which are drawn until they have slid away.
    private var left: [Int: Page] = [:]
    private var following: Task<Void, Never>?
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
        self.isRepeatable = Self.canStartAgain(start)
        self.unfinished = UnfinishedDataEntryFlow(send: send)
        self.words = DataEntryFlowWords(start: start, translations: [:])
    }

    deinit {
        following?.cancel()
    }

    // MARK: The page the flow is on

    private var top: Page {
        get { pages[pages.count - 1] }
        set { pages[pages.count - 1] = newValue }
    }

    public var phase: Phase { top.phase }
    public var missingFields: [String] { top.missingFields }
    public var sendError: String? { top.sendError }

    /// What is filled in on the form the flow is on.
    public var data: [String: HADashboardValue] {
        get { top.data }
        set { top.data = newValue }
    }

    /// The step the flow is on, once there is one.
    public var step: DataEntryFlowStep? { top.step }

    /// Whether the flow is over: it made what it was for, or stopped.
    public var isDone: Bool {
        step.map(Self.isEnd) ?? false
    }

    // MARK: The pages

    /// The page at a place, or the one that was there until the user went back.
    public func page(at index: Int) -> Page {
        pages.indices.contains(index) ? pages[index] : left[index] ?? Page()
    }

    /// Fills in the form of a page.
    public func setData(_ data: [String: HADashboardValue], at index: Int) {
        if pages.indices.contains(index) {
            pages[index].data = data
        }
    }

    /// Whether the page before can be gone back to: not from the end of a flow, nor when its answers
    /// cannot be given again, nor from a step that is being worked on. Reading how that one goes takes the
    /// flow on, so that it would finish behind the user's back or never.
    public func canGoBack(from index: Int) -> Bool {
        index > 0 && isRepeatable && !(page(at: index).step.map { Self.isEnd($0) || Self.isUnderWay($0) } ?? false)
    }

    /// The user went back: this many pages are left, with what was filled in on them. Nothing is sent
    /// until the last of them is answered again.
    public func goBack(to count: Int) {
        guard count > 0, count < pages.count, canGoBack(from: pages.count - 1) else {
            return
        }
        left = Dictionary(uniqueKeysWithValues: pages.indices.dropFirst(count).map { ($0, pages[$0]) })
        pages.removeLast(pages.count - count)
        top.sendError = nil
        isBehind = true
        isSending = false
        answers += 1
    }

    // MARK: Going on

    /// Starts the flow, or reads the step a running one is on, with its words. Once: a page is there
    /// again when the one over it is gone.
    public func begin() async {
        guard !hasBegun else {
            return
        }
        hasBegun = true
        async let translations: Void = loadTranslations(for: start.domain)
        let result = await send(start.firstRequest)
        await translations
        await show(result)
    }

    /// Follows the server's word that a step it works on, or that is finished elsewhere, moved on: for
    /// as long as the flow is there, whichever page is shown.
    public func follow(_ events: AsyncStream<HADashboardValue>) {
        guard following == nil else {
            return
        }
        following = Task { [weak self] in
            for await event in events {
                guard let self else {
                    return
                }
                if isAbout(event) {
                    await refresh()
                }
            }
        }
    }

    /// Sends the form as it is filled in, unless a required field is empty.
    public func submit() async {
        guard let step, step.type == .form, !isSending else {
            return
        }
        top.missingFields = HADashboardFormField.missingRequired(step.dataSchema, in: data)
        guard missingFields.isEmpty else {
            return
        }
        await answer(with: .object(data))
    }

    /// Goes where a menu's option leads.
    public func choose(_ option: String) async {
        guard let step, step.type == .menu, !isSending else {
            return
        }
        await answer(with: ["next_step_id": .string(option)])
    }

    /// Reads again the step the flow is on: after the server said it moved on, or once the user is
    /// back from an external step's website.
    public func refresh() async {
        // What an answer on its way comes back with is newer, and a flow that was gone back in is
        // past the step that is shown.
        guard let step, !isDone, !isSending, !isBehind else {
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

    /// Whether an event of the server's (`data_entry_flow_progressed`) is about this flow.
    public func isAbout(_ event: HADashboardValue) -> Bool {
        guard let flowId = step?.flowId else {
            return false
        }
        return (event["data"]?["flow_id"] ?? event["flow_id"])?.stringValue == flowId
    }

    // MARK: Answers

    private func answer(with body: HADashboardValue) async {
        isSending = true
        answers += 1
        let sent = answers
        top.sendError = nil
        top.answer = body
        if isBehind {
            guard await catchUp(sent) else {
                return
            }
        }
        guard let step else {
            isSending = false
            return
        }
        let result = await send(.submit(type: start.type, flowId: step.flowId, data: body))
        guard sent == answers else {
            await showIfMade(result)
            return
        }
        isSending = false
        if case let .failure(error) = result {
            top.sendError = error.message ?? ""
            return
        }
        await show(result)
    }

    /// Takes a new flow to the page that is shown, with the answers given before. The old one is stopped
    /// first: an integration is not set up twice at once.
    ///
    /// - Returns: Whether the flow is on that page, for its answer to be sent.
    private func catchUp(_ sent: Int) async -> Bool {
        await leave()
        guard sent == answers else {
            return false
        }
        var result = await send(start.firstRequest)
        for index in pages.indices {
            guard sent == answers else {
                await showIfMade(result)
                await stop(result)
                return false
            }
            guard case let .success(value) = result, let step = DataEntryFlowStep(value) else {
                isSending = false
                if case let .failure(error) = result {
                    top.sendError = error.message ?? ""
                } else {
                    top.sendError = ""
                }
                return false
            }
            guard let shown = pages[index].step, shown.stepId == step.stepId, shown.type == step.type else {
                // The flow goes another way this time, which is where the user is now.
                isSending = false
                isBehind = false
                await show(result, from: index)
                return false
            }
            unfinished.request = stopRequest(on: step)
            pages[index].phase = .step(step)
            if index < pages.count - 1 {
                result = await send(.submit(
                    type: start.type,
                    flowId: step.flowId,
                    data: pages[index].answer ?? .object([:])
                ))
            }
        }
        isBehind = false
        return true
    }

    /// Shows what a flow made that the user had gone back in, or started again, before its answer came: it
    /// is there all the same. What is under way in its place is let go of, and stopped.
    private func showIfMade(_ result: Result<HADashboardValue, DashboardPanelError>) async {
        guard case let .success(value) = result, let step = DataEntryFlowStep(value), step.type == .createEntry else {
            return
        }
        let inItsPlace = unfinished.request
        answers += 1
        isSending = false
        isBehind = false
        await show(result)
        if let inItsPlace, inItsPlace != .delete(type: start.type, flowId: step.flowId) {
            _ = await send(inItsPlace)
        }
    }

    /// Stops a flow that was started for a page the user has left, unless it is the one the user is in.
    private func stop(_ result: Result<HADashboardValue, DashboardPanelError>) async {
        guard case let .success(value) = result, let request = DataEntryFlowStep(value).flatMap(stopRequest(on:)),
              request != unfinished.request else {
            return
        }
        _ = await send(request)
    }

    /// What stops the flow on a step, `nil` when it isn't to be stopped.
    private func stopRequest(on step: DataEntryFlowStep) -> DataEntryFlowServerRequest? {
        if case .resume = start {
            return nil
        }
        guard !Self.isEnd(step), !step.flowId.isEmpty else {
            return nil
        }
        return .delete(type: start.type, flowId: step.flowId)
    }

    /// - Parameter index: The place the step has among the pages, when it is there instead of the ones from
    ///   that place on.
    private func show(_ result: Result<HADashboardValue, DashboardPanelError>, from index: Int? = nil) async {
        let sent = answers
        switch result {
        case let .failure(error):
            top.phase = .failed(error.message)
        case let .success(value):
            guard let step = DataEntryFlowStep(value) else {
                top.phase = .failed(nil)
                return
            }
            if let next = step.nextFlow, step.type == .createEntry || step.type == .abort,
               next.type != .unknown {
                // The flow handed over to another, which goes on in its place.
                start = .resume(type: next.type, flowId: next.flowId, handler: step.handler)
                isRepeatable = false
                unfinished.request = nil
                words = DataEntryFlowWords(start: start, translations: words.translations)
                await show(send(.fetch(type: next.type, flowId: next.flowId)), from: index)
                return
            }
            // Before the words are read: the page may go away meanwhile.
            unfinished.request = stopRequest(on: step)
            await loadTranslations(for: words.domain(of: step))
            guard sent == answers else {
                return
            }
            if let index {
                pages = pages.prefix(index) + [Self.page(for: step)]
            } else {
                present(step)
            }
        }
    }

    /// Shows a step: over the one before it, or in its place when it is the same one again, refused or
    /// refreshed, or when that one only said that something else was being done.
    private func present(_ step: DataEntryFlowStep) {
        guard let shown = self.step else {
            top = Self.page(for: step)
            return
        }
        if shown.flowId == step.flowId, shown.stepId == step.stepId, shown.type == step.type {
            top.phase = .step(step)
            top.missingFields = []
        } else if Self.isUnderWay(shown) {
            // What was done there, by the server or on a website, is not done again.
            isRepeatable = false
            top = Self.page(for: step)
        } else {
            pages.append(Self.page(for: step))
        }
    }

    private static func page(for step: DataEntryFlowStep) -> Page {
        var page = Page(phase: .step(step))
        if step.type == .form {
            page.data = HADashboardFormField.initialData(for: step.dataSchema)
        }
        return page
    }

    private static func isEnd(_ step: DataEntryFlowStep) -> Bool {
        step.type == .createEntry || step.type == .abort
    }

    /// Whether the server works on the step, or the user does on a website.
    private static func isUnderWay(_ step: DataEntryFlowStep) -> Bool {
        step.type == .progress || step.type == .external
    }

    /// A flow that was already there, as a discovered device's, would be gone with its first answer.
    private static func canStartAgain(_ start: DataEntryFlowStart) -> Bool {
        if case .resume = start {
            return false
        }
        return true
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
