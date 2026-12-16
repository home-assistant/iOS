import Alamofire
import HAKit
import Shared
import UIKit

/// What a dashboard asks of its server while it is drawn: the past of an entity, a forecast, a
/// picture, and the actions its cards carry out.
///
/// It knows nothing of which dashboard is asking or how it is shown: a card hands the context a
/// request, and whoever owns the context answers it with this.
@MainActor
struct DashboardServerClient {
    let server: Server

    private var connection: NativeHomeConnection? {
        Current.api(for: server).map { NativeHomeConnection(connection: $0.connection) }
    }

    // MARK: - Actions

    /// Toggles an entity the way its domain is toggled: a lock locks, a cover closes, a scene runs.
    ///
    /// - Parameter state: the state the entity is in, which decides which way it goes.
    func toggle(entityId: String, state: String) {
        guard let api = Current.api(for: server) else {
            return
        }
        // The frontend asks the app for the same tap when one of its own tiles is toggled.
        Current.impactFeedback.impactOccurred(style: .light)
        let request: HATypedRequest<HAResponseVoid>
        if let domain = Domain(rawValue: DashboardEntityState.domain(of: entityId)),
           let mainAction = HATypedRequest<HAResponseVoid>.executeMainAction(
               domain: domain,
               entityId: entityId,
               state: state
           ) {
            request = mainAction
        } else {
            request = HATypedRequest<HAResponseVoid>(request: .init(
                type: "call_service",
                data: ["domain": "homeassistant", "service": "toggle", "target": ["entity_id": entityId]]
            ))
        }
        api.connection.send(request) { result in
            if case let .failure(error) = result {
                Current.Log.error("Dashboard: toggling \(entityId) failed: \(error)")
            }
        }
    }

    /// Performs an action a card or a row is configured with.
    func perform(_ call: HADashboardServiceCall) {
        connection?.callService(call)
    }

    // MARK: - History

    /// The most points a card's line is drawn from: more than a card is points wide adds nothing.
    private static let historyPointLimit = 96

    /// Every state an entity was in over the last hours, with when it entered each, oldest first.
    func stateHistory(of entityId: String, hours: Int) async -> [DashboardHistoryPoint] {
        guard let connection else {
            return []
        }
        let start = Date().addingTimeInterval(-Double(max(hours, 1)) * 3600)
        let value = await connection.value("history/history_during_period", data: [
            "start_time": ISO8601DateFormatter().string(from: start),
            "entity_ids": [entityId],
            "minimal_response": true,
            "no_attributes": true,
        ])
        return (value?[entityId]?.arrayValue ?? []).compactMap { entry in
            guard let state = entry["s"]?.stringValue, let changed = entry["lu"]?.doubleValue else {
                return nil
            }
            // The first entry is the state the period opened in, which began before it.
            return DashboardHistoryPoint(date: max(Date(timeIntervalSince1970: changed), start), state: state)
        }
    }

    /// The numbers an entity's state went through, oldest first, thinned to what a small graph
    /// can show. They are the states as they changed, not samples at even intervals, which is close
    /// enough for the shape of a line.
    func history(of entityId: String, hours: Int) async -> [Double] {
        let numbers = await stateHistory(of: entityId, hours: hours).compactMap { Double($0.state) }
        guard numbers.count > Self.historyPointLimit else {
            return numbers
        }
        let stride = Double(numbers.count) / Double(Self.historyPointLimit)
        return (0 ..< Self.historyPointLimit).map { numbers[Int(Double($0) * stride)] }
    }

    /// What a set of entities did over the last hours, newest first.
    func logbook(of entityIds: [String], hours: Int) async -> [HADashboardValue] {
        guard let connection, !entityIds.isEmpty else {
            return []
        }
        let start = Date().addingTimeInterval(-Double(max(hours, 1)) * 3600)
        let value = await connection.value("logbook/get_events", data: [
            "start_time": ISO8601DateFormatter().string(from: start),
            "entity_ids": entityIds,
        ])
        return (value?.arrayValue ?? []).reversed()
    }

    // MARK: - Forecasts

    /// A weather entity's forecast, which the server only gives to a subscription. It lasts as
    /// long as the stream is read.
    func forecasts(of entityId: String, type: String) -> AsyncStream<[HADashboardValue]> {
        AsyncStream { continuation in
            guard let connection else {
                continuation.finish()
                return
            }
            let token = connection.subscribe(
                "weather/subscribe_forecast",
                data: ["entity_id": entityId, "forecast_type": type]
            ) { message in
                continuation.yield(message["forecast"]?.arrayValue ?? [])
            }
            continuation.onTermination = { _ in
                token.cancel()
            }
        }
    }

    // MARK: - Pictures

    func image(for source: DashboardImageSource) async -> UIImage? {
        guard let api = Current.api(for: server) else {
            return nil
        }
        switch source {
        case let .camera(entityId):
            return try? await api.getCameraSnapshot(cameraEntityID: entityId).asyncValue()
        case let .serverPath(path):
            guard let baseURL = await server.activeURL(), let url = URL(string: path, relativeTo: baseURL) else {
                return nil
            }
            return await withCheckedContinuation { continuation in
                api.manager.request(url).validate().responseData { response in
                    continuation.resume(returning: response.data.flatMap(UIImage.init(data:)))
                }
            }
        }
    }
}
