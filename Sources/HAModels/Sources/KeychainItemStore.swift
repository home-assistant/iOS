import Foundation
import Security

/// Reads and writes generic passwords in the Keychain this process shares with its app, which is this
/// device's own. Closures, so that a test can substitute an in-memory one.
public struct KeychainItemStore {
    public var read: (_ service: String, _ account: String) -> Data?
    public var write: (_ data: Data, _ service: String, _ account: String) -> Void
    public var remove: (_ service: String, _ account: String) -> Void

    public init(
        read: @escaping (_ service: String, _ account: String) -> Data?,
        write: @escaping (_ data: Data, _ service: String, _ account: String) -> Void,
        remove: @escaping (_ service: String, _ account: String) -> Void
    ) {
        self.read = read
        self.write = write
        self.remove = remove
    }

    public static var live: KeychainItemStore {
        KeychainItemStore(
            read: { service, account in
                var query = query(service: service, account: account)
                query[kSecReturnData as String] = true
                var result: CFTypeRef?
                SecItemCopyMatching(query as CFDictionary, &result)
                return result as? Data
            },
            write: { data, service, account in
                var item = query(service: service, account: account)
                let update = [kSecValueData as String: data]
                if SecItemUpdate(item as CFDictionary, update as CFDictionary) == errSecItemNotFound {
                    item[kSecValueData as String] = data
                    // Complications are refreshed while the watch is locked too.
                    item[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
                    SecItemAdd(item as CFDictionary, nil)
                }
            },
            remove: { service, account in
                SecItemDelete(query(service: service, account: account) as CFDictionary)
            }
        )
    }

    private static func query(service: String, account: String) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
        ]
    }
}
