import Foundation
import Shared
import Testing

/// Here rather than with the store's users, as only the app's tests have a Keychain.
struct KeychainItemStoreTests {
    private let store = KeychainItemStore.live
    private let service = "KeychainItemStoreTests-\(UUID().uuidString)"

    @Test func keepsReplacesAndRemovesAnItem() {
        defer { store.remove(service, "account") }
        #expect(store.read(service, "account") == nil)

        store.write(Data("first".utf8), service, "account")
        #expect(store.read(service, "account") == Data("first".utf8))

        store.write(Data("second".utf8), service, "account")
        #expect(store.read(service, "account") == Data("second".utf8))
        #expect(store.read(service, "other") == nil)

        store.remove(service, "account")
        #expect(store.read(service, "account") == nil)
    }
}
