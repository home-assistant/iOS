import Foundation

/// The REST endpoints the voice assistants' and Home Assistant Cloud's pages reach, under `/api/`,
/// as the frontend reaches them: `tts_get_url` has an engine speak a sentence and says where its
/// audio is served, `cloud/logout` signs the server out of Cloud.
///
/// These are the only paths ``VoiceRESTAppIntent`` sends anything to, each with `POST`. The ones an
/// address, a password or a code is sent to (`cloud/login` and the others) are not among them: what
/// is secret is no App Intent's parameter.
public enum VoiceEndpoint: String, CaseIterable, Sendable {
    /// `tts_get_url`: `{platform, message, language?, options: {voice?}}`, answered with
    /// `{url, path}`.
    case textToSpeechURL = "tts_get_url"
    /// `cloud/logout`: nothing is sent, and nothing is answered but that it is done.
    case cloudLogout = "cloud/logout"

    /// The fields a sentence to speak is sent with.
    public enum SpeechField: String, CaseIterable, Sendable {
        /// The engine that speaks.
        case platform
        /// What it says.
        case message
        case language
        /// What the engine is told beside: a voice (``voiceOption``).
        case options
    }

    /// The one option the pages give an engine.
    public static let voiceOption = "voice"

    /// The path under `/api/`, component by component.
    public var pathComponents: [String] {
        rawValue.split(separator: "/").map(String.init)
    }

    /// The endpoint a request of the pages is sent to, or `nil` when the path is none of them,
    /// carries a query, or the method is not `POST`.
    public static func endpoint(method: String, path: String) -> VoiceEndpoint? {
        guard HomeAssistantRESTClient.Method(rawValue: method) == .post else {
            return nil
        }
        return VoiceEndpoint(rawValue: path)
    }

    /// Whether a body is what the endpoint is sent.
    public func allows(body: [String: Any]) -> Bool {
        switch self {
        case .textToSpeechURL: Self.isSpeech(body)
        case .cloudLogout: body.isEmpty
        }
    }

    /// Whether a body is a sentence to speak: an engine and a sentence, a language when one is
    /// said, and no option but a voice.
    private static func isSpeech(_ body: [String: Any]) -> Bool {
        let names = Set(SpeechField.allCases.map(\.rawValue))
        guard Set(body.keys).isSubset(of: names),
              body[SpeechField.platform.rawValue] is String,
              body[SpeechField.message.rawValue] is String else {
            return false
        }
        if let language = body[SpeechField.language.rawValue], !(language is String) {
            return false
        }
        guard let options = body[SpeechField.options.rawValue] else {
            return true
        }
        guard let options = options as? [String: Any] else {
            return false
        }
        return options.allSatisfy { $0.key == voiceOption && $0.value is String }
    }
}
