import Foundation
@testable import Shared
import Testing
import UserNotifications

/// What `LocalNotificationDispatcher` hands to the notification center, captured through its
/// `addRequest` seam so nothing is actually scheduled.
struct LocalNotificationDispatcherTests {
    private struct Failure: Error {}

    private final class Requests: @unchecked Sendable {
        private let lock = NSLock()
        private var values: [UNNotificationRequest] = []

        func append(_ request: UNNotificationRequest) {
            lock.lock()
            values.append(request)
            lock.unlock()
        }

        var all: [UNNotificationRequest] {
            lock.lock()
            defer { lock.unlock() }
            return values
        }
    }

    private func dispatcher(failing: Bool = false) -> (LocalNotificationDispatcher, Requests) {
        let requests = Requests()
        let dispatcher = LocalNotificationDispatcher()
        dispatcher.addRequest = { request, completion in
            requests.append(request)
            completion(failing ? Failure() : nil)
        }
        return (dispatcher, requests)
    }

    @Test func aFailedSendStillHandsTheRequestOver() throws {
        let (dispatcher, requests) = dispatcher(failing: true)

        dispatcher.send(.init(id: .serverUnreachable, title: "Signed out", body: "Log in again"))

        let request = try #require(requests.all.first)
        #expect(request.identifier == NotificationIdentifier.serverUnreachable.rawValue)
        #expect(request.content.title == "Signed out")
        #expect(request.content.body == "Log in again")
        #expect(request.trigger == nil)
    }

    @Test func reschedulingMarksTheTitleOnceAndDelaysDelivery() throws {
        let (dispatcher, requests) = dispatcher()
        let content = UNMutableNotificationContent()
        content.title = "Dishwasher"
        content.categoryIdentifier = "SNOOZE"
        content.userInfo = ["tag": "dishes"]

        dispatcher.reschedule(content, after: 600)

        let request = try #require(requests.all.first)
        #expect(request.content.title == "↺ Dishwasher")
        #expect(request.content.categoryIdentifier == "SNOOZE")
        #expect(request.content.userInfo["tag"] as? String == "dishes")
        let trigger = try #require(request.trigger as? UNTimeIntervalNotificationTrigger)
        #expect(trigger.timeInterval == 600)
        #expect(trigger.repeats == false)
        // The original is left as it was.
        #expect(content.title == "Dishwasher")

        let snoozedAgain = try #require(request.content.mutableCopy() as? UNMutableNotificationContent)
        let (failingDispatcher, failedRequests) = self.dispatcher(failing: true)
        failingDispatcher.reschedule(snoozedAgain, after: 60)
        #expect(failedRequests.all.first?.content.title == "↺ Dishwasher")
    }
}
