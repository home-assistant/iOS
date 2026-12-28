import Foundation
@testable import Shared
import Testing

struct WatchSignInPayloadTests {
    @Test(arguments: [WatchSignInPayload.sealed(Data([1, 2])), .failure(.notWaiting), .failure(.otherCode)])
    func survivesTheWire(payload: WatchSignInPayload) {
        #expect(WatchSignInPayload(content: payload.content) == payload)
    }

    @Test func aReasonOfANewerAppIsUnknown() {
        #expect(WatchSignInPayload(content: ["failure": "something new"]) == .failure(.unknown))
        #expect(WatchSignInPayload(content: [:]) == nil)
    }

    @Test func statesOfANewerAppAreUnknown() throws {
        let states = try JSONDecoder().decode([WatchSignInState].self, from: Data(#"["own","iphone","new"]"#.utf8))
        #expect(states == [.own, .iPhone, .unknown])
    }
}
