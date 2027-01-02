#if os(macOS)
import Foundation
import Security

/// The keychain the Catalyst app uses, for the native Mac app to share its items with it.
///
/// A Mac has two keychains. Catalyst always uses the data protection one; for a native app it is opt-in, and
/// KeychainAccess cannot opt in: what it adds goes to the other keychain, where the Catalyst app and the
/// extensions do not see it. Every query here names the data protection keychain.
public struct MacKeychain: ServerManagerKeychain {
    private let service: String

    public init(service: String) {
        self.service = service
    }

    public subscript(key: String) -> String? {
        get {
            guard let data = try? getData(key) else { return nil }
            return String(data: data, encoding: .utf8)
        }
        nonmutating set {
            do {
                if let newValue {
                    try set(Data(newValue.utf8), key: key)
                } else {
                    try remove(key)
                }
            } catch {
                HANetworkingEnvironment.current.log.error("failed to store \(key) in the keychain: \(error)")
            }
        }
    }

    public func allKeys() -> [String] {
        var query = query()
        query[kSecReturnAttributes as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitAll
        var result: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let items = result as? [[String: Any]] else {
            return []
        }
        return items.compactMap { $0[kSecAttrAccount as String] as? String }
    }

    public func getData(_ key: String) throws -> Data? {
        var query = query(key: key)
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        if status == errSecItemNotFound { return nil }
        try check(status)
        return result as? Data
    }

    public func set(_ value: Data, key: String) throws {
        let attributes: [String: Any] = [
            kSecValueData as String: value,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock,
        ]
        let status = SecItemUpdate(query(key: key) as CFDictionary, attributes as CFDictionary)
        guard status == errSecItemNotFound else { return try check(status) }
        try check(SecItemAdd(query(key: key).merging(attributes) { $1 } as CFDictionary, nil))
    }

    public func remove(_ key: String) throws {
        try delete(query(key: key))
    }

    public func removeAll() throws {
        try delete(query())
    }

    private func query(key: String? = nil) -> [String: Any] {
        var query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecUseDataProtectionKeychain as String: true,
        ]
        query[kSecAttrAccount as String] = key
        return query
    }

    private func delete(_ query: [String: Any]) throws {
        let status = SecItemDelete(query as CFDictionary)
        if status != errSecItemNotFound { try check(status) }
    }

    private func check(_ status: OSStatus) throws {
        guard status != errSecSuccess else { return }
        throw NSError(domain: NSOSStatusErrorDomain, code: Int(status), userInfo: [
            NSLocalizedDescriptionKey: SecCopyErrorMessageString(status, nil) as String? ?? "OSStatus \(status)",
        ])
    }
}
#endif
