import Foundation
import Shared

/// The items of a Keychain, by service and account.
final class InMemoryKeychainItems {
    private(set) var items: [[String]: Data] = [:]

    var store: KeychainItemStore {
        KeychainItemStore(
            read: { self.items[[$0, $1]] },
            write: { self.items[[$1, $2]] = $0 },
            remove: { self.items[[$0, $1]] = nil }
        )
    }
}
