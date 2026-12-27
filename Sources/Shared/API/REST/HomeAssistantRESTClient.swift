import Foundation
import PromiseKit

/// Minimal authenticated client for Home Assistant's REST API (`/api/…`).
///
/// It exists for callers that can't use the WebSocket connection — chiefly watchOS, where raw and
/// stream sockets are denied by NECP policy on real watch hardware (see `MagicItem.execute`) — so the
/// same server operations can be expressed over `URLSession`, the one transport watchOS reliably
/// supports. It reuses the server's mTLS-aware session and the same bearer token as every other
/// networking path, so client certificates, security exceptions and token refresh behave identically.
///
/// Compiled on every platform (not just watchOS) so its URL building and error handling stay
/// testable from the iOS unit-test target.
public enum HomeAssistantRESTClient {
    public enum Method: String {
        case get = "GET"
        case post = "POST"
        case delete = "DELETE"
    }

    /// Bounded so a dead route fails visibly instead of leaving an App Intent hanging until the
    /// system kills it.
    public static let defaultTimeout: TimeInterval = 30

    /// How long to wait for a bearer token before failing. The refresh request has no watchdog of
    /// its own and `TokenManager` caches the in-flight refresh promise, so a refresh that never
    /// resolves would otherwise hang every subsequent request (same reasoning as
    /// `WatchServiceCallSender`).
    public static let tokenTimeout: TimeInterval = 10

    /// Performs an authenticated request against `/api/` + `path` and returns the raw body.
    ///
    /// `path` is passed as components rather than a joined string so values that need escaping
    /// (entity ids, action names) can't break out of the path.
    /// A `file` is sent as a multipart form in place of a JSON `body`.
    ///
    /// A 401 says that the server no longer takes the token, which is then refreshed. Some endpoints
    /// answer 401 to a password of something else that is wrong (Home Assistant Cloud's sign-in):
    /// with `keepsTokenWhenRefusedWithCode`, an answer that says why in a `code` is theirs, and the
    /// token is kept.
    public static func send(
        server: Server,
        method: Method = .get,
        path: [String],
        query: [URLQueryItem] = [],
        body: [String: Any]? = nil,
        file: FormFile? = nil,
        headers: [String: String] = [:],
        timeout: TimeInterval = defaultTimeout,
        keepsTokenWhenRefusedWithCode: Bool = false
    ) async throws -> Data {
        let authorized = try await authorizedRequest(
            server: server,
            method: method,
            path: path,
            query: query,
            timeout: timeout
        )
        var request = authorized.request
        for (field, value) in headers {
            request.setValue(value, forHTTPHeaderField: field)
        }
        if let file {
            // A file is the `file` part of a multipart form, as the frontend uploads one.
            let boundary = FormFile.newBoundary()
            request.setValue(FormFile.contentType(boundary: boundary), forHTTPHeaderField: "Content-Type")
            request.httpBody = file.multipartBody(boundary: boundary)
        } else if let body {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONSerialization.data(withJSONObject: body, options: [])
        }

        let (data, response) = try await self.data(for: request, server: server)
        return try accepted(
            data,
            response: response,
            authorized: authorized,
            keepsTokenWhenRefusedWithCode: keepsTokenWhenRefusedWithCode
        )
    }

    /// Posts a file of this device as the `file` part of a multipart form, and returns the raw body
    /// of the answer. The file is never read into memory as a whole, so it can be of any size: the form
    /// is written to the temporary folder first, which needs as much free storage as the file takes.
    ///
    /// `timeout` bounds how long nothing moves, not how long the upload takes.
    public static func upload(
        _ file: FormUpload,
        server: Server,
        path: [String],
        query: [URLQueryItem] = [],
        timeout: TimeInterval
    ) async throws -> Data {
        let boundary = FormFile.newBoundary()
        let body = FileManager.default.temporaryDirectory.appendingPathComponent(boundary)
        defer { try? FileManager.default.removeItem(at: body) }
        try await file.writeMultipartBody(boundary: boundary, to: body)

        let authorized = try await authorizedRequest(
            server: server,
            method: .post,
            path: path,
            query: query,
            timeout: timeout
        )
        var request = authorized.request
        request.setValue(FormFile.contentType(boundary: boundary), forHTTPHeaderField: "Content-Type")
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = timeout
        let (data, response) = try await ServerRequestPerformer.perform(
            request,
            server: server,
            configuration: configuration,
            bodyFile: body
        )
        return try accepted(data, response: response, authorized: authorized)
    }

    /// A request with the server's bearer token, and what the token came from.
    private struct AuthorizedRequest {
        let request: URLRequest
        let tokenManager: TokenManager
        let token: String
    }

    private static func authorizedRequest(
        server: Server,
        method: Method,
        path: [String],
        query: [URLQueryItem],
        timeout: TimeInterval
    ) async throws -> AuthorizedRequest {
        // Synchronous URL evaluation on purpose — see `MagicItem.executeViaREST`. Callers refresh
        // network information before running, so the last-known state is the current one.
        guard let baseURL = server.activeURLUsingLastKnownNetworkState() else {
            throw ServerConnectionError.noActiveURL(server.info.name)
        }

        let url = try url(base: baseURL, path: path, query: query)
        let tokenManager = Current.api(for: server)?.tokenManager ?? TokenManager(server: server)
        let token = try await bearerToken(from: tokenManager)

        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.timeoutInterval = timeout
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue(HomeAssistantAPI.userAgent, forHTTPHeaderField: "User-Agent")
        return AuthorizedRequest(request: request, tokenManager: tokenManager, token: token)
    }

    /// The body of an answer that is not a refusal.
    private static func accepted(
        _ data: Data,
        response: HTTPURLResponse,
        authorized: AuthorizedRequest,
        keepsTokenWhenRefusedWithCode: Bool = false
    ) throws -> Data {
        if response.statusCode == 401, !(keepsTokenWhenRefusedWithCode && refusalCode(in: data) != nil) {
            // The server rejected a token the client still considered valid; invalidate it so the
            // next call refreshes instead of replaying the same rejected credential.
            authorized.tokenManager.handleAccessTokenRejected(authorized.token)
        }

        guard (200 ..< 300).contains(response.statusCode) else {
            throw HomeAssistantRESTError.unacceptableStatus(
                code: response.statusCode,
                body: String(data: data, encoding: .utf8)
            )
        }

        return data
    }

    /// The `code` an endpoint says why it refused a request with, when its answer is JSON that has one.
    public static func refusalCode(in body: Data) -> String? {
        let answer = try? JSONSerialization.jsonObject(with: body) as? [String: Any]
        return answer?["code"] as? String
    }

    /// Performs a request and decodes its JSON body.
    public static func sendForJSON(
        server: Server,
        method: Method = .get,
        path: [String],
        query: [URLQueryItem] = [],
        body: [String: Any]? = nil,
        timeout: TimeInterval = defaultTimeout
    ) async throws -> Any {
        let data = try await send(
            server: server,
            method: method,
            path: path,
            query: query,
            body: body,
            timeout: timeout
        )
        return try JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed])
    }

    /// Builds `{base}/api/{path…}` with `query` appended. Exposed for tests.
    public static func url(base: URL, path: [String], query: [URLQueryItem] = []) throws -> URL {
        var url = base.appendingPathComponent("api", isDirectory: true)
        for component in path {
            url.appendPathComponent(component)
        }

        guard query.isEmpty == false else { return url }

        guard var components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            throw HomeAssistantAPI.APIError.cantBuildURL
        }
        components.queryItems = query
        // A server reads a `+` in a query as a space, and `URLComponents` leaves one as it is.
        components.percentEncodedQuery = components.percentEncodedQuery?.replacingOccurrences(of: "+", with: "%2B")
        guard let queried = components.url else {
            throw HomeAssistantAPI.APIError.cantBuildURL
        }
        return queried
    }

    private static func bearerToken(from tokenManager: TokenManager) async throws -> String {
        try await withCheckedThrowingContinuation { continuation in
            let lock = NSLock()
            var settled = false
            // First caller wins; the loser is discarded so the continuation resumes exactly once.
            // A late token still lands in the shared cache for the next call.
            func settleOnce(_ body: () -> Void) {
                lock.lock()
                let shouldRun = !settled
                settled = true
                lock.unlock()
                if shouldRun { body() }
            }

            // Main queue on purpose — it is the one queue proven to stay serviced on watch
            // hardware (see `MagicItem.executeViaREST`).
            DispatchQueue.main.asyncAfter(deadline: .now() + tokenTimeout) {
                settleOnce {
                    Current.Log.error("Token deadline elapsed for REST request")
                    continuation.resume(throwing: HomeAssistantRESTError.tokenUnavailable)
                }
            }

            tokenManager.bearerToken.done { token, _ in
                settleOnce { continuation.resume(returning: token) }
            }.catch { error in
                settleOnce { continuation.resume(throwing: error) }
            }
        }
    }

    private static func data(for request: URLRequest, server: Server) async throws -> (Data, HTTPURLResponse) {
        try await ServerRequestPerformer.perform(request, server: server)
    }
}
