import Alamofire
import Foundation
import HAAuthKit

/// Sends HAAuthKit's token requests through an Alamofire session, so they get the same
/// server trust and client certificate (mTLS) handling as every other request the app makes.
struct AlamofireAuthTransport: HAAuthTransport {
    let session: Session

    func data(for request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        try await withCheckedThrowingContinuation { continuation in
            // Unvalidated on purpose: the status is `HAAuthAPI`'s to judge.
            session.request(request).response { response in
                switch response.result {
                case let .failure(error):
                    continuation.resume(throwing: error)
                case let .success(data):
                    if let httpResponse = response.response {
                        continuation.resume(returning: (data ?? Data(), httpResponse))
                    } else {
                        continuation.resume(throwing: URLError(.badServerResponse))
                    }
                }
            }
        }
    }
}
