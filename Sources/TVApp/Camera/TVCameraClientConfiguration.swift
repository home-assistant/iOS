import HAKit

/// How to reach a camera over WebRTC, as the server says it: `camera/webrtc/get_client_config`.
struct TVCameraClientConfiguration: Equatable {
    struct IceServer: Equatable {
        let urls: [String]
        let username: String?
        let credential: String?
    }

    let iceServers: [IceServer]
    /// A data channel some cameras wait for before they send anything.
    let dataChannel: String?

    init(data: HAData) {
        let configuration: [String: Any] = data.decode("configuration", fallback: [:])
        self.iceServers = (configuration["iceServers"] as? [[String: Any]] ?? []).compactMap { server in
            let urls = server["urls"] as? [String] ?? (server["urls"] as? String).map { [$0] } ?? []
            guard !urls.isEmpty else {
                return nil
            }
            return IceServer(
                urls: urls,
                username: server["username"] as? String,
                credential: server["credential"] as? String
            )
        }
        self.dataChannel = try? data.decode("dataChannel")
    }
}
