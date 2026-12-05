import Foundation
@testable import Shared
import Testing

struct WebhookErrorTests {
    @Test func everyErrorDescribesItself() {
        #expect(WebhookError.unregisteredIdentifier(handler: "x").errorDescription == L10n.HaApi.ApiError.unknown)
        #expect(
            WebhookError.unexpectedType(given: "String", desire: "Dictionary").errorDescription
                == L10n.HaApi.ApiError.unexpectedType("String", "Dictionary")
        )
        #expect(
            WebhookError.unacceptableStatusCode(500).errorDescription
                == L10n.HaApi.ApiError.unacceptableStatusCode(500)
        )
        #expect(WebhookError.unmappableValue.errorDescription == L10n.HaApi.ApiError.invalidResponse)
        #expect(WebhookError.replaced.errorDescription == "<replaced>")
    }

    @Test func onlyAReplacedRequestCountsAsCancelled() {
        #expect(WebhookError.replaced.isCancelled)
        #expect(WebhookError.unmappableValue.isCancelled == false)
    }
}
