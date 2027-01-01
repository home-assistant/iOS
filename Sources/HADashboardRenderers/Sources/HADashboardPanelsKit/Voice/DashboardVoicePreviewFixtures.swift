import HADashboardUIKit
import SwiftUI

/// What the fixture server answers the voice assistants' pages with: pipelines, engines and
/// exposed entities shaped as a Home Assistant 2026.12 server sends them.
public enum DashboardVoicePreviewFixtures {
    public static let localId = "01jlocal00000000000000000"
    public static let homeAssistantId = "01maacr7evm66cxwqsh21j2kh8"

    /// The fixture home of the settings' pages, on a server that has Assist and Cloud set up, as
    /// the pages only offer the assistants whose integration is there.
    @MainActor public static let context: DashboardContext = {
        var hass = DashboardConfigPreviewFixtures.hass
        hass.components.formUnion(["conversation", "assist_pipeline", "cloud"])
        let context = DashboardContext(
            hass: hass,
            states: DashboardStateStore(entities: DashboardConfigPreviewFixtures.states),
            describer: DashboardPreviewFixtures.describer,
            wording: DashboardWording(
                userData: ["language": "en", "time_zone": "server"],
                translations: DashboardConfigPreviewFixtures.translations,
                timeZone: DashboardPanelsPreviewFixtures.timeZone
            )
        )
        context.connectRenderer()
        return context
    }()

    public static let pipelines: HADashboardValue = [
        "pipelines": [
            [
                "id": .string(homeAssistantId), "name": "Home Assistant", "language": "en",
                "conversation_engine": "conversation.home_assistant", "conversation_language": "en",
                "prefer_local_intents": false, "stt_engine": .null, "stt_language": .null, "tts_engine": .null,
                "tts_language": .null, "tts_voice": .null, "wake_word_entity": .null, "wake_word_id": .null,
            ],
            [
                "id": .string(localId), "name": "Local", "language": "en",
                "conversation_engine": "conversation.home_assistant", "conversation_language": "en",
                "prefer_local_intents": false, "stt_engine": "stt.faster_whisper", "stt_language": "en",
                "tts_engine": "tts.piper", "tts_language": "en_US", "tts_voice": "en_US-amy-medium",
                "wake_word_entity": .null, "wake_word_id": .null,
            ],
        ],
        "preferred_pipeline": .string(homeAssistantId),
    ]

    public static let exposedEntities: HADashboardValue = [
        "exposed_entities": [
            "light.ceiling": ["conversation": true, "cloud.alexa": true, "cloud.google_assistant": false],
            "light.floor_lamp": ["conversation": true],
            "cover.blinds": ["conversation": true, "cloud.google_assistant": true],
            "switch.coffee_machine": ["conversation": false],
        ],
    ]

    public static let aliases: [String: [String?]] = [
        "light.ceiling": [nil, "Big light", "Main light"],
        "cover.blinds": ["Shades"],
    ]

    public static let assistDevices: HADashboardValue = [
        ["device_id": "voice_kitchen", "pipeline_entity": "select.kitchen_satellite_assistant"],
        ["device_id": "desk_bulb", "pipeline_entity": .null],
    ]

    public static let pipelineRuns: [String: HADashboardValue] = [
        homeAssistantId: [
            ["pipeline_run_id": "01jrun0000000000000000001", "timestamp": "2026-12-21T19:02:11.120000+00:00"],
            ["pipeline_run_id": "01jrun0000000000000000002", "timestamp": "2026-12-21T21:40:03.480000+00:00"],
        ],
    ]

    /// The events of a past run: a sentence heard, understood and answered aloud.
    public static func runEvents(_ runId: String) -> HADashboardValue {
        [
            event("run-start", "2026-12-21T21:40:03.480000+00:00", [
                "pipeline": .string(homeAssistantId), "language": "en", "conversation_id": "01jconv0000000000000000001",
                "runner_data": ["stt_binary_handler_id": 1, "timeout": 300],
            ]),
            event("stt-start", "2026-12-21T21:40:03.490000+00:00", [
                "engine": "stt.faster_whisper",
                "metadata": [
                    "language": "en", "format": "wav", "codec": "pcm", "bit_rate": 16, "sample_rate": 16000,
                    "channel": 1,
                ],
            ]),
            event("stt-vad-end", "2026-12-21T21:40:05.900000+00:00", ["timestamp": 2400]),
            event("stt-end", "2026-12-21T21:40:06.320000+00:00", ["stt_output": ["text": "turn on the ceiling light"]]),
            event("intent-start", "2026-12-21T21:40:06.330000+00:00", [
                "engine": "conversation.home_assistant", "language": "en", "intent_input": "turn on the ceiling light",
                "conversation_id": "01jconv0000000000000000001", "device_id": .null, "satellite_id": .null,
                "prefer_local_intents": false,
            ]),
            event("intent-end", "2026-12-21T21:40:06.380000+00:00", [
                "processed_locally": true,
                "intent_output": intentOutput("Turned on the light"),
            ]),
            event("tts-start", "2026-12-21T21:40:06.390000+00:00", [
                "engine": "tts.piper", "language": "en_US", "voice": "en_US-amy-medium",
                "tts_input": "Turned on the light", "acknowledge_override": false,
            ]),
            event("tts-end", "2026-12-21T21:40:07.010000+00:00", [
                "tts_output": [
                    "media_id": "media-source://tts/tts.piper?message=Turned+on+the+light",
                    "token": "abc.mp3", "url": "/api/tts_proxy/abc.mp3", "mime_type": "audio/mpeg",
                ],
            ]),
            event("run-end", "2026-12-21T21:40:07.020000+00:00", .null),
        ]
    }

    /// What a pipeline says of a run from text that it does not understand.
    public static func textRunEvents(_ options: PipelineRunOptions) -> [HADashboardValue] {
        [
            event("run-start", "2026-12-22T08:00:00.000000+00:00", [
                "pipeline": .string(options.pipelineId ?? homeAssistantId), "language": "en",
                "conversation_id": "01jconv0000000000000000002",
                "runner_data": ["stt_binary_handler_id": .null, "timeout": 300],
            ]),
            event("intent-start", "2026-12-22T08:00:00.010000+00:00", [
                "engine": "conversation.home_assistant", "language": "en", "intent_input": .string(options.text),
                "conversation_id": "01jconv0000000000000000002", "device_id": .null, "satellite_id": .null,
                "prefer_local_intents": false,
            ]),
            event("intent-end", "2026-12-22T08:00:00.050000+00:00", [
                "processed_locally": true,
                "intent_output": intentOutput("Turned on the light"),
            ]),
            event("run-end", "2026-12-22T08:00:00.060000+00:00", .null),
        ]
    }

    /// What the fixture server answers a request that changes nothing it keeps.
    public static func answer(_ request: VoiceServerRequest) -> HADashboardValue {
        switch request {
        case .pipelineLanguages:
            ["languages": ["de", "en", "nl"]]
        case .conversationAgents:
            ["agents": [
                ["id": "conversation.home_assistant", "name": "Home Assistant", "supported_languages": ["en"]],
                ["id": "conversation.chatgpt", "name": "ChatGPT", "supported_languages": "*"],
            ]]
        case .speechToTextEngines:
            ["providers": [
                ["engine_id": "stt.faster_whisper", "supported_languages": ["en"]],
                ["engine_id": "stt.home_assistant_cloud", "supported_languages": ["en-US", "en-GB"]],
            ]]
        case .textToSpeechEngines:
            ["providers": [
                ["engine_id": "tts.piper", "supported_languages": ["en_US", "en_GB"]],
                ["engine_id": "tts.google_translate_en_com", "supported_languages": ["en", "en-us", "en-gb"]],
            ]]
        case .textToSpeechVoices:
            ["voices": [
                ["voice_id": "en_US-amy-medium", "name": "Amy (medium)"],
                ["voice_id": "en_US-ryan-high", "name": "Ryan (high)"],
            ]]
        case .wakeWords:
            ["wake_words": [["id": "ok_nabu", "name": "Okay Nabu", "phrase": "okay nabu"]]]
        case .textToSpeechURL:
            ["url": "http://homeassistant.local:8123/api/tts_proxy/abc.mp3", "path": "/api/tts_proxy/abc.mp3"]
        case .languageScores:
            ["languages": ["en-US": ["cloud": 3, "focused_local": 2, "full_local": 3]], "preferred_language": "en-US"]
        default:
            .null
        }
    }

    private static func event(_ type: String, _ timestamp: String, _ data: HADashboardValue) -> HADashboardValue {
        ["type": .string(type), "timestamp": .string(timestamp), "data": data]
    }

    private static func intentOutput(_ speech: String) -> HADashboardValue {
        [
            "conversation_id": "01jconv0000000000000000001",
            "continue_conversation": false,
            "response": [
                "response_type": "action_done",
                "language": "en",
                "speech": ["plain": ["speech": .string(speech), "extra_data": .null]],
                "data": ["success": [["type": "entity", "name": "Ceiling light", "id": "light.ceiling"]], "failed": []],
            ],
        ]
    }
}
