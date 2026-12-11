import Alamofire
import Foundation
import HAAuthKit

/// Sends HAAuthKit's token requests through an Alamofire session, so they get the same server trust
/// and client certificate (mTLS) handling as every other request the app makes.
struct AlamofireAuthTransport: HAAuthTransport {
    let session: Session

    func data(for request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        try await withCheckedThrowingContinuation { continuation in
            // Unvalidated on purpose: the status is `HAAuthAPI`'s to judge.
            session.request(request).response { response in
                continuation.resume(with: Self.answer(from: response.result, response: response.response))
            }
        }
    }

    /// What a finished request amounts to for HAAuthKit: the body with the HTTP response, or the
    /// failure. A request that ended without either is a failure too.
    static func answer(
        from result: Swift.Result<Data?, AFError>,
        response: HTTPURLResponse?
    ) -> Swift.Result<(Data, HTTPURLResponse), Error> {
        switch (result, response) {
        case let (.failure(error), _):
            return .failure(error)
        case let (.success(data), response?):
            return .success((data ?? Data(), response))
        case (.success, nil):
            return .failure(URLError(.badServerResponse))
        }
    }
}
