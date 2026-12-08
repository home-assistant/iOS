import Foundation
import WebKit

/// A navigation response with a chosen frame and HTTP response, for the response-policy delegate.
final class StubNavigationResponse: WKNavigationResponse {
    private let stubbedResponse: URLResponse
    private let stubbedIsForMainFrame: Bool

    init(
        url: URL,
        statusCode: Int,
        headerFields: [String: String]? = nil,
        isForMainFrame: Bool = true
    ) {
        self.stubbedResponse = HTTPURLResponse(
            url: url,
            statusCode: statusCode,
            httpVersion: nil,
            headerFields: headerFields
        ) ?? URLResponse()
        self.stubbedIsForMainFrame = isForMainFrame
        super.init()
        // Kept alive for the rest of the run: WebKit's `dealloc` releases the API object that only its
        // own initialisers create, so releasing a plainly initialised instance crashes.
        _ = Unmanaged.passRetained(self)
    }

    override var isForMainFrame: Bool { stubbedIsForMainFrame }
    override var response: URLResponse { stubbedResponse }
}
