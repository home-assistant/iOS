import Foundation
@testable import Shared
import Testing

struct OwnProfileFieldTests {
    @Test func fieldsCarryTheServersNames() {
        #expect(OwnProfileField.allCases.map(\.rawValue) == ["name", "picture"])
    }

    @Test func aNameAndAPictureAreAllowed() {
        #expect(OwnProfileField.allows(["name": "Alex"]))
        #expect(OwnProfileField.allows(["picture": "/api/image/serve/abc/512x512"]))
        #expect(OwnProfileField.allows(["name": "Alex", "picture": NSNull()]))
    }

    @Test func anyOtherChangeIsNot() {
        #expect(!OwnProfileField.allows([:]))
        #expect(!OwnProfileField.allows(["name": " "]))
        #expect(!OwnProfileField.allows(["name": NSNull()]))
        #expect(!OwnProfileField.allows(["picture": ""]))
        #expect(!OwnProfileField.allows(["picture": 1]))
        #expect(!OwnProfileField.allows(["name": "Alex", "user_id": "someone-else"]))
        #expect(!OwnProfileField.allows(["person_id": "someone-else"]))
    }
}
