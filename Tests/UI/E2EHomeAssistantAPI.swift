import XCTest

/// Home Assistant's own API, for a flow to set up what it needs on the server and to read back what
/// the app did there. Logs in the way `Tools/home_assistant_e2e_auth.py` does.
final class E2EHomeAssistantAPI {
    /// How long the server gets to answer a request.
    private static let timeout: TimeInterval = 30

    private let baseURL: URL
    private var token: (value: String, issued: Date)?

    init(baseURL: String = E2EFlow.Instance.url) {
        self.baseURL = URL(string: baseURL)!
    }

    func state(of entityID: String) -> String? {
        (get("api/states/\(entityID)") as? [String: Any])?["state"] as? String
    }

    @discardableResult
    func callService(_ domain: String, _ service: String, _ data: [String: Any] = [:], response: Bool = false) -> Any? {
        post("api/services/\(domain)/\(service)\(response ? "?return_response" : "")", json: data)
    }

    func waitForState(of entityID: String, toBe expected: String, timeout: TimeInterval) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        repeat {
            if state(of: entityID) == expected {
                return true
            }
            RunLoop.current.run(until: Date().addingTimeInterval(0.5))
        } while Date() < deadline
        return false
    }

    /// Sends one command over the websocket API, which is where what has no REST endpoint lives.
    @discardableResult
    func command(_ type: String, _ payload: [String: Any] = [:]) -> Any? {
        var url = URLComponents(url: URL(string: "api/websocket", relativeTo: baseURL)!, resolvingAgainstBaseURL: true)!
        url.scheme = url.scheme == "https" ? "wss" : "ws"
        let socket = URLSession.shared.webSocketTask(with: url.url!)
        socket.resume()
        defer { socket.cancel(with: .normalClosure, reason: nil) }

        func receive() -> [String: Any] {
            var message: [String: Any] = [:]
            let done = DispatchSemaphore(value: 0)
            socket.receive { result in
                if case let .success(.string(text)) = result {
                    message = (try? JSONSerialization.jsonObject(with: Data(text.utf8))) as? [String: Any] ?? [:]
                }
                done.signal()
            }
            // A server that stays connected without answering would otherwise hold the flow for good.
            if done.wait(timeout: .now() + Self.timeout) == .timedOut {
                socket.cancel(with: .goingAway, reason: nil)
                XCTFail("Home Assistant did not answer \(type) over the websocket")
            }
            return message
        }

        func send(_ object: [String: Any]) {
            let data = (try? JSONSerialization.data(withJSONObject: object)) ?? Data()
            socket.send(.string(String(decoding: data, as: UTF8.self))) { _ in }
        }

        // The server speaks first, asking for the token, and confirms it before taking commands.
        _ = receive()
        send(["type": "auth", "access_token": accessToken()])
        _ = receive()
        send(payload.merging(["id": 1, "type": type]) { _, new in new })
        let result = receive()
        XCTAssertEqual(result["success"] as? Bool, true, "Home Assistant refused \(type): \(result)")
        return result["result"]
    }

    func get(_ path: String) -> Any? {
        send(request(path, authorized: true))
    }

    @discardableResult
    func post(_ path: String, json: [String: Any]) -> Any? {
        var request = request(path, authorized: true)
        request.httpMethod = "POST"
        request.httpBody = try? JSONSerialization.data(withJSONObject: json)
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        return send(request)
    }

    // MARK: - Private

    private func request(_ path: String, authorized: Bool) -> URLRequest {
        var request = URLRequest(url: URL(string: path, relativeTo: baseURL)!)
        request.timeoutInterval = Self.timeout
        if authorized {
            request.setValue("Bearer \(accessToken())", forHTTPHeaderField: "Authorization")
        }
        return request
    }

    private func send(_ request: URLRequest) -> Any? {
        var result: Any?
        let done = DispatchSemaphore(value: 0)
        URLSession.shared.dataTask(with: request) { data, _, _ in
            result = data.flatMap { try? JSONSerialization.jsonObject(with: $0, options: .fragmentsAllowed) }
            done.signal()
        }.resume()
        done.wait()
        return result
    }

    /// Access tokens last half an hour, which a flow can outlive.
    private func accessToken() -> String {
        if let token, Date().timeIntervalSince(token.issued) < 20 * 60 {
            return token.value
        }

        // The client's ID doubles as its redirect URI: sharing a host is what lets Home Assistant accept
        // the pair without a real redirect target.
        let client = baseURL.absoluteString.hasSuffix("/") ? baseURL.absoluteString : baseURL.absoluteString + "/"
        var flow = request("auth/login_flow", authorized: false)
        flow.httpMethod = "POST"
        flow.httpBody = try? JSONSerialization.data(withJSONObject: [
            "client_id": client,
            "handler": ["homeassistant", NSNull()],
            "redirect_uri": client,
            "type": "authorize",
        ])
        let flowID = (send(flow) as? [String: Any])?["flow_id"] as? String ?? ""

        var login = request("auth/login_flow/\(flowID)", authorized: false)
        login.httpMethod = "POST"
        login.httpBody = try? JSONSerialization.data(withJSONObject: [
            "client_id": client,
            "username": E2EFlow.Instance.username,
            "password": E2EFlow.Instance.password,
        ])
        let code = (send(login) as? [String: Any])?["result"] as? String ?? ""

        var exchange = request("auth/token", authorized: false)
        exchange.httpMethod = "POST"
        var form = URLComponents()
        form.queryItems = [
            URLQueryItem(name: "client_id", value: client),
            URLQueryItem(name: "code", value: code),
            URLQueryItem(name: "grant_type", value: "authorization_code"),
        ]
        exchange.httpBody = form.percentEncodedQuery?.data(using: .utf8)
        exchange.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let value = (send(exchange) as? [String: Any])?["access_token"] as? String ?? ""

        XCTAssertFalse(value.isEmpty, "Could not log in to Home Assistant's API")
        token = (value, Date())
        return value
    }
}
