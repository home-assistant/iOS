@testable import Shared
import SwiftUI
import Testing

/// The convenience lookups every theme provider gets resolve against the last used server.
struct FrontendThemeProviderDefaultsTests {
    @Test func lookupsWithoutAServerAskForTheLastUsedOne() throws {
        let provider = RecordingFrontendThemeProvider()
        let frontendColor = try #require(FrontendColors.allCases.first)

        #expect(provider.color(of: "primary-color") == .red)
        #expect(provider.color(frontendColor) == .blue)
        #expect(provider.colorLookups == [nil, nil])
    }
}
