import Foundation
import HAKit

/// What the server says while a camera's WebRTC stream is being set up: the events of
/// `camera/webrtc/offer`.
enum TVCameraSignal: Equatable {
    /// The stream's session, which the TV's own candidates are sent under.
    case session(id: String)
    case answer(sdp: String)
    case candidate(sdp: String, mid: String?, lineIndex: Int32)
    case error(message: String)
    /// Nothing to act on: the end of the candidates, or a kind this app does not know.
    case unknown

    init(data: HAData) {
        let type: String = data.decode("type", fallback: "")
        switch type {
        case "session":
            self = .session(id: data.decode("session_id", fallback: ""))
        case "answer":
            self = .answer(sdp: data.decode("answer", fallback: ""))
        case "candidate":
            let candidate: [String: Any] = data.decode("candidate", fallback: [:])
            guard let sdp = candidate["candidate"] as? String, !sdp.isEmpty else {
                self = .unknown
                return
            }
            let lineIndex = candidate["sdpMLineIndex"] as? NSNumber
            // A candidate needs one of the two to be taken: the frontend says "0" when it has neither.
            let mid = candidate["sdpMid"] as? String ?? (lineIndex == nil ? "0" : nil)
            self = .candidate(sdp: sdp, mid: mid, lineIndex: lineIndex?.int32Value ?? 0)
        case "error":
            self = .error(message: data.decode("message", fallback: ""))
        default:
            self = .unknown
        }
    }
}
