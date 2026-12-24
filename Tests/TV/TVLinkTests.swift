import Foundation
@testable import Shared
import Testing
@testable import TVApp

@MainActor
struct TVLinkTests {
    @Test func anAreasLinkLeadsToIt() throws {
        for id in ["kitchen", "living_room", "kök ute"] {
            let url = try #require(TVLink.url(areaId: id))
            #expect(url.absoluteString.hasPrefix("homeassistant-dev://navigate/home/areas-"))
            #expect(TVLink.route(for: url) == .home(viewPath: "areas-\(id)"))
        }
    }

    @Test func otherLinksLeadNowhere() throws {
        for address in [
            "homeassistant-dev://navigate/lovelace/0",
            "homeassistant-dev://call_service/light.turn_on",
            "https://navigate/home/areas-kitchen",
        ] {
            let url = try #require(URL(string: address))
            #expect(TVLink.route(for: url) == nil)
        }
    }

    @Test func aLinkIsKeptUntilItsPageIsShown() throws {
        let model = TVHomeModel.preview
        model.linkedRoute = nil
        try model.open(#require(URL(string: "https://example.com")))
        #expect(model.linkedRoute == nil)
        model.alert = .unavailable
        try model.open(#require(TVLink.url(areaId: "kitchen")))
        #expect(model.linkedRoute == .home(viewPath: "areas-kitchen"))
        #expect(model.alert == nil)
        model.linkedRoute = nil
    }
}
