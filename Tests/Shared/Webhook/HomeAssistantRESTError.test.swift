import Foundation
@testable import Shared
import Testing

struct HomeAssistantRESTErrorTests {
    @Test func aStatusWithoutABodyDescribesOnlyTheStatus() {
        #expect(
            HomeAssistantRESTError.unacceptableStatus(code: 502, body: nil).errorDescription
                == L10n.AppIntents.Error.httpStatus(502)
        )
        #expect(
            HomeAssistantRESTError.unacceptableStatus(code: 502, body: "  \n").errorDescription
                == L10n.AppIntents.Error.httpStatus(502)
        )
    }

    @Test func aStatusWithABodyCarriesTheServersReason() {
        #expect(
            HomeAssistantRESTError.unacceptableStatus(code: 400, body: " Bad template \n").errorDescription
                == "\(L10n.AppIntents.Error.httpStatus(400)) - Bad template"
        )
    }

    @Test func theOtherFailuresDescribeThemselves() {
        #expect(HomeAssistantRESTError.invalidResponse.errorDescription == L10n.AppIntents.Error.invalidResponse)
        #expect(HomeAssistantRESTError.tokenUnavailable.errorDescription == L10n.AppIntents.Error.tokenUnavailable)
    }
}
