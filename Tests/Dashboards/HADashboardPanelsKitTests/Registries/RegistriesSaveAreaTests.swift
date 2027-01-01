import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

/// What the area editor's sheet tells the page that opened it once the server took the form.
@MainActor
struct RegistriesSaveAreaTests {
    private let host = DashboardRegistriesPreviewHost()

    /// Saves an area called "Wine cellar" and says what went wrong and which new areas were told.
    private func save(areaId: String?) async -> (failure: String?, created: [String]) {
        var created: [String] = []
        let failure = await host.saveArea(["name": "Wine cellar"], areaId: areaId, original: [:]) {
            created.append($0)
        }
        return (failure, created)
    }

    @Test func aNewAreaIsToldByTheNameTheServerGaveIt() async {
        let outcome = await save(areaId: nil)
        #expect(outcome.failure == nil)
        #expect(outcome.created == ["wine_cellar"])
        #expect(host.requests.map(\.changesServer) == [true])
    }

    @Test func anAreaThatExistsIsNotNew() async {
        let outcome = await save(areaId: "cellar")
        #expect(outcome.failure == nil)
        #expect(outcome.created.isEmpty)
    }

    @Test func anAreaTheServerRefusesIsNotNew() async {
        host.failure = "The name Wine cellar (wine cellar) is already in use"
        let outcome = await save(areaId: nil)
        #expect(outcome.failure == "The name Wine cellar (wine cellar) is already in use")
        #expect(outcome.created.isEmpty)
    }
}
