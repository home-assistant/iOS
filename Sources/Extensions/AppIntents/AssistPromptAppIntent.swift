import AppIntents
import Foundation
import Shared

@available(watchOS 9.4, *)
struct AssistPromptAppIntent: AppIntent, CustomIntentMigratedAppIntent {
    // Carries over shortcuts built with the deprecated SiriKit AssistIntent
    static let intentClassName = "AssistIntent"

    static var title: LocalizedStringResource = .init(
        "app_intents.assist_prompt.title",
        defaultValue: "Assist prompt"
    )

    static var description = IntentDescription(.init(
        "app_intents.assist_prompt.description.v2",
        defaultValue: "Sends a request in plain words to Assist, the assistant built into Home Assistant, and returns its answer"
    ))

    @Parameter(
        title: .init("app_intents.assist_prompt.prompt.title", defaultValue: "Prompt"),
        description: .init(
            "app_intents.assist_prompt.prompt.description",
            defaultValue: "What to ask or tell Assist, in plain words"
        )
    )
    var prompt: String

    /// Optional so a Siri phrase runs without a follow-up; nil uses the first server's preferred pipeline.
    @Parameter(
        title: .init("app_intents.assist.pipeline.title", defaultValue: "Pipeline"),
        description: .init(
            "app_intents.assist_prompt.pipeline.description",
            defaultValue: "Leave empty to use the preferred pipeline of your first server"
        )
    )
    var pipeline: AssistPipelineEntity?

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        await Current.connectivity.refreshNetworkInformation()
        // A saved pipeline outlives its server, and its id means nothing to a different one.
        let server: Server
        if let pipeline {
            guard let pipelineServer = Current.servers.server(for: .init(rawValue: pipeline.serverId)),
                  SiriServerExposure.isExposed(serverId: pipeline.serverId) else {
                throw ShortcutAppIntentError(L10n.AppIntents.Error.noServer)
            }
            server = pipelineServer
        } else {
            let hidden = SiriServerExposure.hiddenServerIds()
            guard let firstServer = Current.servers.all.first(where: { !hidden.contains($0.identifier.rawValue) }) else {
                throw ShortcutAppIntentError(L10n.AppIntents.Error.noServer)
            }
            server = firstServer
        }

        guard server.info.version >= .conversationWebhook else {
            throw ShortcutAppIntentError(HomeAssistantAPI.APIError.mustUpgradeHomeAssistant(
                current: server.info.version,
                minimum: .conversationWebhook
            ).localizedDescription)
        }

        let result = try await AppIntentServerAPI.assist(
            server: server,
            prompt: prompt,
            pipelineId: pipeline?.pipelineId
        )
        return .result(value: result)
    }
}

#if canImport(AppIntents, _version: 301.2.12) && !os(watchOS)
@available(iOS 27.3, macOS 27.3, *)
extension AssistPromptAppIntent: ToolIntent {}
#endif
