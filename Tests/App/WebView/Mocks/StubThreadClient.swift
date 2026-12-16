import Foundation
import Shared

/// A Thread credential store that saves nothing, answering every save with `saveError` and recording what
/// it was asked to keep.
final class StubThreadClient: ThreadClientProtocol {
    var saveError: Error?
    private(set) var savedCredentials: [(macExtendedAddress: String, operationalDataSet: String)] = []

    func retrieveAllCredentials() async throws -> [ThreadCredential] { [] }

    func saveCredential(macExtendedAddress: String, operationalDataSet: String) async throws {
        savedCredentials.append((macExtendedAddress, operationalDataSet))
        if let saveError {
            throw saveError
        }
    }

    func saveCredential(
        macExtendedAddress: String,
        operationalDataSet: String,
        completion: @escaping (Error?) -> Void
    ) {
        savedCredentials.append((macExtendedAddress, operationalDataSet))
        completion(saveError)
    }

    func deleteCredential(macExtendedAddress: String, completion: @escaping (Error?) -> Void) {
        completion(nil)
    }
}
