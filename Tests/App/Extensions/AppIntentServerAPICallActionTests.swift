import Foundation
import HAKit
import HAKit_Mocks
@testable import Shared
import Testing

/// Actions on iOS: `POST /api/services/<domain>/<service>` on the server's HAKit connection.
struct AppIntentServerAPICallActionTests {
    @Test func aCallTheServerNeverAnswersTimesOutAndIsCancelled() async {
        let connection = HAMockConnection()

        await #expect(throws: ShortcutAppIntentError.self) {
            try await AppIntentServerAPI.callActionViaREST(
                on: connection,
                domain: "cover",
                service: "close_cover",
                data: ["entity_id": "cover.living_room"],
                returnResponse: false,
                timeout: 0.05
            )
        }

        #expect(connection.cancelledRequests.map(\.type) == [.rest(.post, "services/cover/close_cover")])
    }

    @Test func anAnsweredCallReturnsTheResponseAndIsNotCancelled() async throws {
        let connection = HAMockConnection()

        let call = Task {
            try await AppIntentServerAPI.callActionViaREST(
                on: connection,
                domain: "script",
                service: "good_morning",
                data: ["entity_id": "script.good_morning"],
                returnResponse: true,
                timeout: 5
            )
        }
        let pending = try await firstRequest(on: connection)
        pending.completion(.success(.dictionary([
            "changed_states": [Any](),
            "service_response": ["greeting": "Good morning"],
        ])))

        let response = try await call.value

        #expect(pending.request.type == .rest(.post, "services/script/good_morning"))
        #expect(pending.request.queryItems == [URLQueryItem(name: "return_response", value: nil)])
        #expect(pending.request.data["entity_id"] as? String == "script.good_morning")
        #expect((response.response as? [String: Any])?["greeting"] as? String == "Good morning")
        #expect(connection.cancelledRequests.isEmpty)
    }

    /// Without a response asked for, the server answers with the changed states alone.
    @Test func aCallWithoutAResponseAsksForNone() async throws {
        let connection = HAMockConnection()

        let call = Task {
            try await AppIntentServerAPI.callActionViaREST(
                on: connection,
                domain: "light",
                service: "turn_on",
                data: [:],
                returnResponse: false,
                timeout: 5
            )
        }
        let pending = try await firstRequest(on: connection)
        pending.completion(.success(.array([])))

        let response = try await call.value

        #expect(pending.request.queryItems.isEmpty)
        #expect(!response.hasResponse)
    }

    /// The server reports an action that failed with an error status, which HAKit turns into a failure.
    @Test func aFailedActionThrows() async throws {
        let connection = HAMockConnection()

        let call = Task {
            try await AppIntentServerAPI.callActionViaREST(
                on: connection,
                domain: "notify",
                service: "mobile_app_phone",
                data: ["message": "Hi"],
                returnResponse: false,
                timeout: 5
            )
        }
        try await firstRequest(on: connection).completion(.failure(.external(.init(
            code: "500",
            message: #"{"message": "Device not connected"}"#
        ))))

        await #expect(throws: HAError.self) { try await call.value }
    }

    private func firstRequest(on connection: HAMockConnection) async throws -> HAMockConnection.PendingRequest {
        for _ in 0 ..< 600 {
            if let pending = connection.pendingRequests.first {
                return pending
            }
            try await Task.sleep(nanoseconds: 5_000_000)
        }
        throw RequestNeverSent()
    }

    private struct RequestNeverSent: Error {}
}
