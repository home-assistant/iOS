import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The automations' REST intent reads, writes and deletes a stored configuration at its own path,
/// and sends nothing anywhere else.
struct AutomationsEndpointTests {
    @Test func everyRESTRequestOfThePagesIsOneTheIntentSends() throws {
        for request in AutomationsServerRequest.restSamples {
            let method = try #require(request.method)
            let path = try #require(request.path)
            let allowed = try #require(AutomationsEndpoint.request(method: method.rawValue, path: path), "\(path)")
            #expect(allowed.method.rawValue == method.rawValue)
            #expect(allowed.components == ["config", allowed.endpoint.rawValue, "config", "1700000000001"])
        }
        #expect(AutomationsServerRequest.restSamples.count == 9)
    }

    @Test func theEndpointsAreTheThreeKindsOfConfiguration() {
        #expect(AutomationsEndpoint.allCases.map(\.rawValue) == ["automation", "script", "scene"])
        #expect(Set(AutomationsEndpoint.allCases.map(\.rawValue)) == Set(ConfigAutomationKind.allCases.map(\.rawValue)))
        #expect(AutomationsEndpoint.configComponent == "config")
        #expect(Set(AutomationsHTTPMethod.allCases.map(\.rawValue)) == ["GET", "POST", "DELETE"])
    }

    @Test(arguments: AutomationsEndpoint.allCases, ["GET", "POST", "DELETE"])
    func aConfigurationIsReadWrittenAndDeletedAtItsPath(endpoint: AutomationsEndpoint, method: String) throws {
        let request = try #require(
            AutomationsEndpoint.request(method: method, path: "config/\(endpoint.rawValue)/config/good_night")
        )
        #expect(request.endpoint == endpoint)
        #expect(request.method.rawValue == method)
        #expect(request.components == ["config", endpoint.rawValue, "config", "good_night"])
    }

    /// The pages write an id as one percent-encoded component: it is handed on as it is, for the
    /// client to encode.
    @Test func anIdIsHandedOnAsItIs() throws {
        let path = try #require(AutomationsServerRequest.config(kind: .automation, id: "Morning lights #1?").path)
        #expect(path == "config/automation/config/Morning%20lights%20%231%3F")
        let request = try #require(AutomationsEndpoint.request(method: "GET", path: path))
        #expect(request.components.last == "Morning lights #1?")
        let url = try HomeAssistantRESTClient.url(
            base: #require(URL(string: "http://ha.example.com:8123")),
            path: request.components
        )
        #expect(
            url
                .absoluteString == "http://ha.example.com:8123/api/config/automation/config/Morning%20lights%20%231%3F"
        )
    }

    @Test(arguments: [
        ("GET", "config/core/check_config"),
        ("POST", "services/homeassistant/restart"),
        ("GET", "config/automation/config"),
        ("GET", "config/automation/config/"),
        ("GET", "config/automation/config/a/b"),
        ("GET", "config/automation/config/a%2Fb"),
        ("GET", "config/automation/config/.."),
        ("GET", "config/automation/config/%2E%2E"),
        ("GET", "config/automation/config/."),
        ("GET", "config/automation/config/a%5Cb"),
        ("GET", "config/automation/config/a%0Ab"),
        ("GET", "config/automation/config/a?x=1"),
        ("GET", "config/automation/config/a#b"),
        ("GET", "/config/automation/config/a"),
        ("GET", "config/group/config/a"),
        ("GET", "config/automation/other/a"),
        ("GET", "other/automation/config/a"),
        ("GET", "config/config_entries/entry/a"),
        ("PUT", "config/automation/config/a"),
        ("PATCH", "config/scene/config/a"),
        ("get", "config/script/config/a"),
        ("GET", ""),
    ])
    func nothingElseIsSent(method: String, path: String) {
        #expect(AutomationsEndpoint.request(method: method, path: path) == nil)
    }

    @Test func aConfigurationIsWrittenWholeAsAnObject() throws {
        let body = try AutomationsRESTAppIntent.body(for: .post, bodyJSON: #"{"alias":"Morning","description":null}"#)
        #expect(body?["alias"] as? String == "Morning")
        // A field the editor cleared stays in what is written.
        #expect(body?["description"] is NSNull)
        #expect(throws: ShortcutAppIntentError.self) {
            try AutomationsRESTAppIntent.body(for: .post, bodyJSON: nil)
        }
        #expect(throws: ShortcutAppIntentError.self) {
            try AutomationsRESTAppIntent.body(for: .post, bodyJSON: "[1]")
        }
        #expect(throws: ShortcutAppIntentError.self) {
            try AutomationsRESTAppIntent.body(for: .post, bodyJSON: "not json")
        }
    }

    @Test func nothingIsReadOrDeletedWithABody() throws {
        let read = try AutomationsRESTAppIntent.body(for: .get, bodyJSON: nil)
        #expect(read == nil)
        let deleted = try AutomationsRESTAppIntent.body(for: .delete, bodyJSON: nil)
        #expect(deleted == nil)
        #expect(throws: ShortcutAppIntentError.self) {
            try AutomationsRESTAppIntent.body(for: .get, bodyJSON: "{}")
        }
        #expect(throws: ShortcutAppIntentError.self) {
            try AutomationsRESTAppIntent.body(for: .delete, bodyJSON: #"{"alias":"x"}"#)
        }
    }
}
