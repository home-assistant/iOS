/// Holds the TV's candidates back until the server has given the stream a session to send them under.
@MainActor
final class TVCameraCandidateSender {
    private var send: (([String: Any]) -> Void)?
    private var waiting: [[String: Any]] = []

    nonisolated init() {}

    func add(_ candidate: [String: Any]) {
        if let send {
            send(candidate)
        } else {
            waiting.append(candidate)
        }
    }

    func begin(sending send: @escaping ([String: Any]) -> Void) {
        self.send = send
        waiting.forEach(send)
        waiting = []
    }
}
