import Foundation
@testable import Shared

final class RecordingServerManagerKeychain: ServerManagerKeychain {
    enum Call: Equatable {
        case set(String)
        case setKeepingStoredToken(String)
        case getStoredData(String)
    }

    let storage = FakeServerManagerKeychain()
    private(set) var calls: [Call] = []

    func removeAll() throws {
        try storage.removeAll()
    }

    func allKeys() -> [String] {
        storage.allKeys()
    }

    func getData(_ key: String) throws -> Data? {
        try storage.getData(key)
    }

    func set(_ value: Data, key: String) throws {
        calls.append(.set(key))
        try storage.set(value, key: key)
    }

    func remove(_ key: String) throws {
        try storage.remove(key)
    }

    func setKeepingStoredToken(_ value: Data, key: String) throws {
        calls.append(.setKeepingStoredToken(key))
        try storage.set(value, key: key)
    }

    func getStoredData(_ key: String) throws -> Data? {
        calls.append(.getStoredData(key))
        return try storage.getData(key)
    }
}
