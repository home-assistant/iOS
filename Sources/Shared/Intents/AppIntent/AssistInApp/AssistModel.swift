import Foundation
import GRDB
import HAKit

public struct PipelineResponse: HADataDecodable {
    public let preferredPipeline: String
    public let pipelines: [Pipeline]

    public init(data: HAData) throws {
        self.preferredPipeline = try data.decode("preferred_pipeline")
        self.pipelines = try data.decode("pipelines")
    }

    public init(preferredPipeline: String, pipelines: [Pipeline]) {
        self.preferredPipeline = preferredPipeline
        self.pipelines = pipelines
    }
}

// `Pipeline` itself lives in the `HAModels` package; this maps the websocket payload.
extension Pipeline: @retroactive HADataDecodable {
    public init(data: HAData) throws {
        try self.init(
            conversationEngine: try? data.decode("conversation_engine"),
            conversationLanguage: try? data.decode("conversation_language"),
            id: data.decode("id"),
            language: try? data.decode("language"),
            name: data.decode("name"),
            sttEngine: try? data.decode("stt_engine"),
            sttLanguage: try? data.decode("stt_language"),
            ttsEngine: try? data.decode("tts_engine"),
            ttsLanguage: try? data.decode("tts_language"),
            ttsVoice: try? data.decode("tts_voice"),
            wakeWordEntity: try? data.decode("wake_word_entity"),
            wakeWordId: try? data.decode("wake_word_id")
        )
    }
}

public struct AssistResponse: HADataDecodable {
    public init(data: HAData) throws {
        self.data = try? data.decode("data")
        let type = try data.decode("type") as String
        if let eventType = AssistEvent(rawValue: type) {
            self.type = eventType
        } else {
            Current.Log.error("Unknown assist event type: \(type)")
            self.type = .unknown
        }
        self.timestamp = try data.decode("timestamp")
    }

    public struct AssistData: HADataDecodable {
        public let pipeline: String?
        public let language: String?
        public let intentOutput: IntentOutput?
        public let runnerData: RunnerData?
        public let sttOutput: SttOutput?
        public let ttsOutput: TtsOutput?
        public let code: String?
        public let message: String?
        public var chatLogDelta: ChatLogDelta?
        /// Sent in an `intent-progress` event once the server starts speaking the response while the
        /// agent is still writing it, so its audio can be played before the run ends.
        public let ttsStartStreaming: Bool

        public init(data: HAData) throws {
            self.pipeline = try? data.decode("data")
            self.language = try? data.decode("language")
            self.intentOutput = try? data.decode("intent_output")
            self.chatLogDelta = try? data.decode("chat_log_delta")
            self.ttsStartStreaming = (try? data.decode("tts_start_streaming")) ?? false
            self.runnerData = try? data.decode("runner_data")
            self.sttOutput = try? data.decode("stt_output")
            self.ttsOutput = try? data.decode("tts_output")
            self.code = try? data.decode("code")
            self.message = try? data.decode("message")
        }

        /// What the event carried, for a log: what was said and what was answered are named, not
        /// written out.
        var loggedDescription: String {
            let fields: [String?] = [
                pipeline.map { "pipeline: \($0)" },
                language.map { "language: \($0)" },
                runnerData.map { "runnerData: \($0)" },
                sttOutput.map { _ in "sttOutput: \(LogRedactionPlaceholder.assistRequest.rawValue)" },
                intentOutput.map {
                    "intentOutput: \(LogRedactionPlaceholder.assistResponse.rawValue), " +
                        "continueConversation: \($0.continueConversation)"
                },
                chatLogDelta.map { _ in "chatLogDelta: \(LogRedactionPlaceholder.assistResponse.rawValue)" },
                ttsOutput.map {
                    "ttsOutput: \(LogRedactionPlaceholder.audioURL.rawValue), streamResponse: \($0.streamResponse)"
                },
                ttsStartStreaming ? "ttsStartStreaming: true" : nil,
                code.map { "code: \($0)" },
                message.map { "message: \($0)" },
            ]
            return fields.compactMap { $0 }.joined(separator: ", ")
        }

        public struct ChatLogDelta: HADataDecodable {
            /// Set on the first delta of each chat log message, nil on the deltas that continue it.
            public let role: Role?
            public let content: String?
            public init(data: HAData) throws {
                self.role = (try? data.decode("role") as String).map { Role(rawValue: $0) ?? .unknown }
                self.content = try? data.decode("content")
            }

            public enum Role: String {
                case assistant
                case toolResult = "tool_result"
                case unknown
            }
        }

        public struct SttOutput: HADataDecodable {
            public let text: String?
            public init(data: HAData) throws {
                self.text = try? data.decode("text")
            }
        }

        public struct TtsOutput: HADataDecodable {
            public let urlPath: String?
            /// Set in `run-start` only: whether the server can speak the response while it is still
            /// being written, instead of only once the whole text is known.
            public let streamResponse: Bool
            public init(data: HAData) throws {
                // Even though API name it 'url' it is just the path without the base url
                self.urlPath = try? data.decode("url")
                self.streamResponse = (try? data.decode("stream_response")) ?? false
            }
        }

        public struct RunnerData: HADataDecodable {
            public init(data: HAData) throws {
                self.sttBinaryHandlerId = try? data.decode("stt_binary_handler_id")
                self.timeout = try? data.decode("timeout")
            }

            public let sttBinaryHandlerId: Int?
            public let timeout: Int?
        }

        public struct IntentOutput: HADataDecodable {
            public init(data: HAData) throws {
                self.response = try? data.decode("response")
                self.conversationId = try? data.decode("conversation_id")
                self.continueConversation = (try? data.decode("continue_conversation")) ?? false
            }

            public let response: Response?
            public let conversationId: String?
            public let continueConversation: Bool
        }

        public struct Response: HADataDecodable {
            public init(data: HAData) throws {
                self.speech = try data.decode("speech")
            }

            public let speech: Speech
        }

        public struct Speech: HADataDecodable {
            public init(data: HAData) throws {
                self.plain = try data.decode("plain")
            }

            public let plain: Plain
        }

        public struct Plain: HADataDecodable {
            public init(data: HAData) throws {
                self.speech = try data.decode("speech")
            }

            public let speech: String
        }
    }

    public let type: AssistEvent
    public let data: AssistData?
    public let timestamp: String
}

public enum AssistEvent: String, Codable {
    case runStart = "run-start"
    case runEnd = "run-end"
    case wakeWordStart = "wake_word-start"
    case wakeWordEnd = "wake_word-end"
    case sttStart = "stt-start"
    case sttVadStart = "stt-vad-start"
    case sttVadEnd = "stt-vad-end"
    case sttEnd = "stt-end"
    case intentStart = "intent-start"
    case intentEnd = "intent-end"
    case ttsStart = "tts-start"
    case ttsEnd = "tts-end"
    case intentProgress = "intent-progress"
    case error = "error"
    case unknown

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let rawValue = try container.decode(String.self)
        self = AssistEvent(rawValue: rawValue) ?? .unknown
    }
}

// `AssistPipelines` itself lives in the `HAModels` package; these map the websocket payload and
// provide its database-backed queries.
public extension AssistPipelines {
    init(serverId: String, pipelineResponse: PipelineResponse) {
        self.init(
            serverId: serverId,
            preferredPipeline: pipelineResponse.preferredPipeline,
            pipelines: pipelineResponse.pipelines
        )
    }

    /// The pipeline a run asking for `pipelineId` targets: that one, or the server's preferred
    /// pipeline when no id is given.
    func pipeline(id pipelineId: String?) -> Pipeline? {
        let id = pipelineId.flatMap { $0.isEmpty ? nil : $0 } ?? preferredPipeline
        return pipelines.first { $0.id == id }
    }

    /// The cached pipeline a run on `serverId` targets, or nil when it is not in the cache — the
    /// server's pipelines were never fetched, or the pipeline was added since.
    static func cachedPipeline(id pipelineId: String?, serverId: String) -> Pipeline? {
        do {
            return try Current.database().read { db in
                try AssistPipelines
                    .filter(Column(DatabaseTables.AssistPipelines.serverId.rawValue) == serverId)
                    .fetchOne(db)
            }?.pipeline(id: pipelineId)
        } catch {
            Current.Log.error("Failed to read cached Assist pipelines: \(error.localizedDescription)")
            return nil
        }
    }

    static func config() throws -> [AssistPipelines]? {
        try Current.database().read({ db in
            try AssistPipelines.fetchAll(db)
        })
    }

    /// Delete pipelines whose server no longer exists (orphan pipelines).
    static func deleteOrphans(keepingServerIds serverIds: [String]) throws {
        _ = try Current.database().write { db in
            try AssistPipelines
                .filter(!serverIds.contains(Column(DatabaseTables.AssistPipelines.serverId.rawValue)))
                .deleteAll(db)
        }
    }
}
