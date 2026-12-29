import Foundation
import HADashboardKit
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// What a dashboard follows on its server for as long as it is shown: forecasts, to-do lists,
/// templates, timers, calendars and events. Each is a subscription whose messages come back as a
/// stream, which finishes when the server cannot be reached or refuses it.
///
/// `.isolatedEnvironment`: the server and its API are installed per test.
@Suite(.isolatedEnvironment)
@MainActor
struct DashboardServerClientStreamsTests {
    @Test func aForecastFollowsTheWeathersMessages() async throws {
        let stub = DashboardTestServer.install(events: [
            "weather/subscribe_forecast": [["forecast": [["temperature": 21]]], ["type": "other"]],
        ])
        let forecasts = await first(2, of: stub.client.forecasts(of: "weather.home", type: "hourly"))
        #expect(forecasts == [[["temperature": 21]], []])
        let request = try #require(stub.connection.subscriptions.first)
        #expect(request.data["entity_id"] as? String == "weather.home")
        #expect(request.data["forecast_type"] as? String == "hourly")
    }

    @Test func aToDoListFollowsItsItems() async throws {
        let stub = DashboardTestServer.install(events: [
            "todo/item/subscribe": [["items": [["summary": "Milk"]]], [:]],
        ])
        let lists = await first(2, of: stub.client.todoItems(of: "todo.shopping"))
        #expect(lists == [[["summary": "Milk"]], []])
        #expect(stub.connection.subscriptions.first?.data["entity_id"] as? String == "todo.shopping")
    }

    @Test func aTemplateIsRenderedAgainWhenWhatItReadsChanges() async throws {
        let stub = DashboardTestServer.install(events: [
            "render_template": [
                ["result": "on", "listeners": ["all": false]],
                ["unrelated": true],
                ["error": "UndefinedError", "level": "ERROR"],
            ],
        ])
        let request = DashboardTemplateRequest(template: "{{ states('light.a') }}", strict: true)
        let results = await first(2, of: stub.client.renderTemplate(request))
        #expect(results.first == .rendered("on"))
        guard case .error = results.last else {
            Issue.record("Expected the template's error, got \(results)")
            return
        }
        let sent = try #require(stub.connection.subscriptions.first)
        #expect(sent.data["template"] as? String == "{{ states('light.a') }}")
        #expect(sent.data["strict"] as? Bool == true)
    }

    @Test func aTimerListKeepsEveryTimerAcrossItsMessages() async {
        let stub = DashboardTestServer.install(events: [
            "timer_list/item/subscribe": [
                ["type": "timers", "timers": [["timer_id": "a"]]],
                ["timer": ["timer_id": "b"]],
                ["event_type": "removed", "timer": ["timer_id": "a"]],
            ],
        ])
        let timers = await first(3, of: stub.client.timerListTimers(of: "timer_list.kitchen"))
        #expect(timers.map { $0.compactMap { $0["timer_id"]?.stringValue } } == [["a"], ["a", "b"], ["b"]])
    }

    @Test func aCalendarFollowsItsEventsOverAStretch() async throws {
        let stub = DashboardTestServer.install(events: [
            "calendar/event/subscribe": [["events": [["summary": "Dentist"]]], [:]],
        ])
        let start = Date(timeIntervalSince1970: 0)
        let events = await first(2, of: stub.client.calendarEvents(
            of: "calendar.home",
            from: start,
            to: start.addingTimeInterval(86400)
        ))
        #expect(events == [[["summary": "Dentist"]], []])
        let sent = try #require(stub.connection.subscriptions.first)
        #expect(sent.data["start"] as? String == ISO8601DateFormatter().string(from: start))
        #expect(sent.data["end"] as? String == ISO8601DateFormatter().string(from: start.addingTimeInterval(86400)))
    }

    @Test func eventsOfOneTypeAreFollowedByThatType() async throws {
        let stub = DashboardTestServer.install(events: ["subscribe_events": [["event_type": "test"]]])
        let events = await first(1, of: stub.client.events(ofType: "test"))
        #expect(events == [["event_type": "test"]])
        #expect(stub.connection.subscriptions.first?.data["event_type"] as? String == "test")
    }

    @Test func everyEventIsFollowedWhenNoTypeIsNamed() async {
        let stub = DashboardTestServer.install(events: ["subscribe_events": [["event_type": "any"]]])
        _ = await first(1, of: stub.client.events(ofType: ""))
        #expect(stub.connection.subscriptions.first?.data.isEmpty == true)
    }

    @Test func refusedSubscriptionsFinish() async {
        let stub = DashboardTestServer.install()
        let client = stub.client
        await #expect(first(1, of: client.renderTemplate(DashboardTemplateRequest(template: "x"))).isEmpty)
        await #expect(first(1, of: client.events(ofType: "test")).isEmpty)
        await #expect(first(1, of: client.bootstrapProgress()).isEmpty)
    }

    @Test func nothingIsFollowedOnAServerThatCannotBeReached() async {
        let client = DashboardServerClient(server: DashboardTestServer.installUnreachable())
        await #expect(first(1, of: client.forecasts(of: "weather.home", type: "daily")).isEmpty)
        await #expect(first(1, of: client.todoItems(of: "todo.shopping")).isEmpty)
        await #expect(first(1, of: client.renderTemplate(DashboardTemplateRequest(template: "x"))).isEmpty)
        await #expect(first(1, of: client.timerListTimers(of: "timer_list.kitchen")).isEmpty)
        await #expect(first(1, of: client.calendarEvents(of: "calendar.home", from: Date(), to: Date())).isEmpty)
        await #expect(first(1, of: client.events(ofType: "")).isEmpty)
        await #expect(first(1, of: client.bootstrapProgress()).isEmpty)
    }

    /// Up to the first `count` elements of a stream, fewer when it finishes before; the stream is
    /// then dropped, which ends its subscription.
    private func first<Element>(_ count: Int, of stream: AsyncStream<Element>) async -> [Element] {
        var elements: [Element] = []
        for await element in stream {
            elements.append(element)
            if elements.count == count {
                break
            }
        }
        return elements
    }
}
