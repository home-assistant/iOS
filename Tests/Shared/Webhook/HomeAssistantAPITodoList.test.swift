import Foundation
import HAKit
@testable import Shared
import Testing

/// The todo helpers send their service call over the API's connection and finish once it answers.
struct HomeAssistantAPITodoListTests {
    @Test func completingAnItemCallsTheUpdateService() async throws {
        let api = HomeAssistantAPI(server: .fake())
        let connection = RespondingHAConnection { _ in .success(.empty) }
        api.connection = connection

        try await api.completeTodoItem(listId: "todo.shopping", itemId: "milk")

        #expect(connection.sentCommands == ["services/todo/update_item"])
        #expect(connection.sentData.first?["status"] as? String == "completed")
        #expect(connection.sentData.first?["item"] as? String == "milk")
    }

    @Test func aFailedCallThrows() async {
        let api = HomeAssistantAPI(server: .fake())
        api.connection = RespondingHAConnection { _ in .failure(.internal(debugDescription: "refused")) }

        await #expect(throws: HAError.self) {
            try await api.completeTodoItem(listId: "todo.shopping", itemId: "milk")
        }
    }
}
