import HADashboardUIKit
import SwiftUI

/// The Model Context Protocol server's part of the AI page (`mcp-pref`): reads whether its
/// integration is set up and what it serves, sets it up, and removes it. The page owns it, for
/// what it asks and says to outlive the rows it is shown in.
@MainActor
final class DashboardMCPServerModel: ObservableObject {
    /// The integration's entry; `nil` in it while there is none.
    @Published private(set) var state = DashboardSystemLoadState<ConfigEntry?>.loading
    @Published private(set) var apis: [MCPServerAPI] = []
    /// The server's version, which its documentation's address depends on.
    @Published private(set) var version: String?
    @Published private(set) var isEnabling = false
    /// The flow that sets the integration up or changes its options.
    @Published var flow: DataEntryFlowStart?
    @Published var isAskingToDisable = false
    /// What went wrong, or what is left to do.
    @Published var failure: String?

    private let send: (SystemPagesServerRequest) async -> Result<HADashboardValue, SystemPagesServerError>
    private let sendFlow: (DataEntryFlowServerRequest) async -> Result<HADashboardValue, DashboardPanelError>

    init(
        send: @escaping (SystemPagesServerRequest) async -> Result<HADashboardValue, SystemPagesServerError>,
        sendFlow: @escaping (DataEntryFlowServerRequest) async -> Result<HADashboardValue, DashboardPanelError>
    ) {
        self.send = send
        self.sendFlow = sendFlow
    }

    convenience init(host: some DashboardSystemPagesHost) {
        self.init(send: { await host.systemPages($0) }, sendFlow: { await host.dataEntryFlow($0) })
    }

    /// The entry that serves the protocol: there, and not disabled.
    var enabledEntry: ConfigEntry? {
        entry.flatMap { $0.isDisabled ? nil : $0 }
    }

    private var entry: ConfigEntry? {
        state.value.flatMap { $0 }
    }

    /// `_load`.
    func load() async {
        if version == nil, case let .success(configuration) = await send(.coreConfig) {
            version = configuration["version"]?.stringValue
        }
        switch await send(.configEntries(domain: MCPServerAPI.domain)) {
        case let .success(value):
            let entry = ConfigEntry.list(from: value).first
            if let entry, !entry.isDisabled {
                switch await send(.languageModelAPIs) {
                case let .success(value):
                    apis = MCPServerAPI.list(from: value)
                case let .failure(error):
                    state = .failed(error.message)
                    return
                }
            }
            state = .loaded(entry)
        case let .failure(error):
            state = .failed(error.message)
        }
    }

    /// `_enable`: an entry that was disabled is enabled; without one the integration is set up.
    /// Its flow only asks to confirm, which pressing the button did.
    func enable(strings: SystemPagesCoreStrings) async {
        isEnabling = true
        defer { isEnabling = false }
        if let entry {
            await enable(entry, strings: strings)
            return
        }
        let created = await sendFlow(.create(
            type: .configFlow,
            body: ["handler": .string(MCPServerAPI.domain)]
        ))
        guard var step = step(of: created, strings: strings) else {
            return
        }
        if step.type == .form {
            let confirmed = await sendFlow(.submit(type: .configFlow, flowId: step.flowId, data: [:]))
            guard let next = self.step(of: confirmed, strings: strings) else {
                return
            }
            step = next
        }
        if step.type == .form {
            flow = .resume(type: .configFlow, flowId: step.flowId, handler: MCPServerAPI.domain)
        } else {
            await load()
        }
    }

    /// `_configure`.
    func configure() {
        if let entry {
            flow = .options(entryId: entry.entryId, domain: entry.domain)
        }
    }

    /// `_disable`, once confirmed: the integration's entry is deleted.
    func disable(strings: SystemPagesCoreStrings) async {
        guard let entry else {
            return
        }
        switch await send(.deleteConfigEntry(entryId: entry.entryId)) {
        case .success:
            state = .loaded(nil)
            apis = []
        case let .failure(error):
            say(strings.mcpDisableError, error.message)
        }
    }

    private func enable(_ entry: ConfigEntry, strings: SystemPagesCoreStrings) async {
        switch await send(.enableConfigEntry(entryId: entry.entryId)) {
        case let .success(answer):
            if RegistriesConfigEntryDetails.requiresRestart(answer) {
                failure = strings.mcpEnableRestart
            }
            await load()
        case let .failure(error):
            say(strings.mcpEnableEntryError, error.message)
        }
    }

    /// The step a flow is on, or `nil` once what went wrong was said.
    private func step(
        of answer: Result<HADashboardValue, DashboardPanelError>,
        strings: SystemPagesCoreStrings
    ) -> DataEntryFlowStep? {
        switch answer {
        case let .success(value):
            if let step = DataEntryFlowStep(value) {
                return step
            }
            say(strings.mcpEnableError, nil)
        case let .failure(error):
            say(strings.mcpEnableError, error.message)
        }
        return nil
    }

    private func say(_ title: String, _ message: String?) {
        failure = [title, message].compactMap { $0 }.joined(separator: "\n")
    }
}
