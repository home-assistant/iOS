import Foundation
import HAKit
#if os(macOS)
import AppKit
#else
import UIKit
#endif

/// Reads what an entity's screen shows beyond its state, over the REST API: its last day, its
/// picture, a weather forecast. Each is read when a screen opens, not polled.
public enum WatchEntityContentFetcher {
    /// The path of the request for an entity's history from a moment on.
    public static func historyPath(since start: Date) -> [String] {
        ["api", "history", "period", ISO8601DateFormatter().string(from: start)]
    }

    /// The body that asks a weather entity for its hourly forecast.
    public static func forecastBody(entityId: String) -> [String: Any] {
        ["entity_id": entityId, "type": "hourly"]
    }

    #if os(watchOS)
    /// Calls `completion` on the main queue, with `nil` when the history could not be read.
    public static func fetchHistory(
        entityId: String,
        server: Server,
        now: Date = Current.date(),
        completion: @escaping (WatchEntityHistory?) -> Void
    ) {
        let start = now.addingTimeInterval(-WatchEntityHistory.span)
        request(
            path: historyPath(since: start),
            query: WatchEntityHistory.queryItems(entityId: entityId, end: now),
            server: server
        ) { data in
            completion(data.flatMap { try? WatchEntityHistory(data: $0, start: start, end: now) })
        }
    }

    /// Reads a picture the server names by a path of its own, such as cover art or a camera's view.
    public static func fetchImage(path: String, server: Server, completion: @escaping (UIImage?) -> Void) {
        let parts = path.split(separator: "?", maxSplits: 1).map(String.init)
        let query = parts.count > 1 ? URLComponents(string: "?" + parts[1])?.queryItems ?? [] : []
        request(
            path: parts[0].split(separator: "/").map(String.init),
            query: query,
            server: server
        ) { data in
            completion(data.flatMap(UIImage.init(data:)))
        }
    }

    /// Asks a weather entity for its next hours. Empty when the server has none.
    public static func fetchForecast(
        entityId: String,
        server: Server,
        completion: @escaping ([WatchEntityForecast]) -> Void
    ) {
        let body = try? JSONSerialization.data(withJSONObject: forecastBody(entityId: entityId))
        request(
            path: ["api", "services", Domain.weather.rawValue, "get_forecasts"],
            query: [URLQueryItem(name: "return_response", value: nil)],
            body: body,
            server: server
        ) { data in
            completion(data.map { WatchEntityForecast.forecasts(from: $0, entityId: entityId) } ?? [])
        }
    }

    private static func request(
        path: [String],
        query: [URLQueryItem],
        body: Data? = nil,
        server: Server,
        completion: @escaping (Data?) -> Void
    ) {
        let finish: (Data?) -> Void = { data in
            DispatchQueue.main.async { completion(data) }
        }
        // Synchronous URL evaluation on purpose — see `MagicItem.executeViaREST`.
        guard let baseURL = server.activeURLUsingLastKnownNetworkState(),
              var components = URLComponents(
                  url: path.reduce(baseURL) { $0.appendingPathComponent($1) },
                  resolvingAgainstBaseURL: false
              ) else {
            finish(nil)
            return
        }
        components.queryItems = query.isEmpty ? nil : query
        guard let url = components.url else {
            finish(nil)
            return
        }
        let tokenManager = Current.api(for: server)?.tokenManager ?? TokenManager(server: server)
        tokenManager.bearerToken.done { token, _ in
            var request = URLRequest(url: url)
            request.timeoutInterval = 12
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
            request.setValue(HomeAssistantAPI.userAgent, forHTTPHeaderField: "User-Agent")
            if let body {
                request.httpMethod = "POST"
                request.httpBody = body
                request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            }
            Task {
                do {
                    let (data, http) = try await ServerRequestPerformer.perform(request, server: server)
                    finish((200 ..< 300).contains(http.statusCode) ? data : nil)
                } catch {
                    finish(nil)
                }
            }
        }.catch { _ in
            finish(nil)
        }
    }
    #endif
}
