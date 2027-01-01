import Foundation
import HAKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The data entry flows' App Intent sends only the frontend's flow requests, and the server's
/// refusals are said in its own words.
struct DataEntryFlowAppIntentTests {
    @Test func endpointsAreTheFrontends() {
        #expect(DataEntryFlowEndpoint.allCases.map(\.rawValue) == [
            "config/config_entries/flow",
            "config/config_entries/options/flow",
            "config/config_entries/subentries/flow",
            "repairs/issues/fix",
            "config/config_entries/flow_handlers",
        ])
    }

    @Test(arguments: [
        DataEntryFlowEndpoint.configFlow, .optionsFlow, .subentriesFlow, .repairsFlow,
    ])
    func aFlowIsStartedAndItsStepsReadAnsweredAndStopped(endpoint: DataEntryFlowEndpoint) throws {
        let start = try #require(DataEntryFlowEndpoint.request(method: "POST", path: endpoint.rawValue))
        #expect(start.components == endpoint.rawValue.split(separator: "/").map(String.init))
        for method in ["GET", "POST", "DELETE"] {
            let step = try #require(DataEntryFlowEndpoint.request(
                method: method,
                path: endpoint.rawValue + "/01JFLOW_a-1"
            ))
            #expect(step.components.last == "01JFLOW_a-1")
            #expect(step.query.isEmpty)
        }
        #expect(DataEntryFlowEndpoint.request(method: "GET", path: endpoint.rawValue) == nil)
        #expect(DataEntryFlowEndpoint.request(method: "DELETE", path: endpoint.rawValue) == nil)
    }

    @Test func handlersAreOnlyReadOfATheirTypes() throws {
        let helpers = try #require(DataEntryFlowEndpoint.request(
            method: "GET",
            path: "config/config_entries/flow_handlers?type=helper"
        ))
        #expect(helpers.components == ["config", "config_entries", "flow_handlers"])
        #expect(helpers.query == [URLQueryItem(name: "type", value: "helper")])
        #expect(
            DataEntryFlowEndpoint
                .request(method: "GET", path: "config/config_entries/flow_handlers?type=device") == nil
        )
        #expect(
            DataEntryFlowEndpoint
                .request(method: "POST", path: "config/config_entries/flow_handlers?type=helper") == nil
        )
        #expect(DataEntryFlowEndpoint.request(method: "GET", path: "config/config_entries/flow_handlers") == nil)
    }

    @Test(arguments: [
        ("GET", "config/config_entries/entry"),
        ("POST", "config/config_entries/entry/abc/reload"),
        ("DELETE", "config/config_entries/flow/../entry/abc"),
        ("POST", "config/config_entries/flow/abc/def"),
        ("POST", "config/config_entries/flow/abc?x=1"),
        ("PUT", "config/config_entries/flow/abc"),
        ("POST", "services/homeassistant/restart"),
        ("POST", "repairs/issues/fix/"),
    ])
    func anythingElseIsRefused(method: String, path: String) {
        #expect(DataEntryFlowEndpoint.request(method: method, path: path) == nil)
    }

    @Test func theFrontendsAddressIsTheServersWithoutAPath() throws {
        let url = try #require(URL(string: "https://home.example.com:8443/ha/lovelace"))
        #expect(DataEntryFlowAppIntent.frontendBase(of: url) == "https://home.example.com:8443")
    }

    @MainActor
    @Test func aRefusalIsSaidInTheServersWords() {
        let refusal = HomeAssistantRESTError.unacceptableStatus(
            code: 400,
            body: #"{"message": "Invalid handler specified"}"#
        )
        #expect(DashboardServerClient.flowErrorMessage(refusal) == "Invalid handler specified")
        let other = HomeAssistantRESTError.unacceptableStatus(code: 500, body: "Server error")
        #expect(DashboardServerClient.flowErrorMessage(other) == other.localizedDescription)
    }

    /// A flow's step can hold a password, which the server quotes when it refuses it.
    @Test func whatTheServerQuotesOfARefusedStepIsNotLogged() {
        let refusal = HomeAssistantRESTError.unacceptableStatus(
            code: 400,
            body: #"{"message": "User input malformed: expected str @ data['pin']. Got 'hunter2'"}"#
        )
        #expect(DashboardServerClient.loggedReason(refusal) == "HTTP 400")
        let external = HAError.external(.init(code: "invalid_format", message: "Got 'hunter2'"))
        #expect(DashboardServerClient.loggedReason(external) == "invalid_format")
        #expect(DashboardServerClient.loggedReason(HomeAssistantRESTError.tokenUnavailable) == "tokenUnavailable")
    }

    @Test func translationsAreReadOfTheDashboardsAndFlowsCategoriesOnly() {
        #expect(DashboardTranslationCategory.allCases.map(\.rawValue) == [
            "entity", "entity_component", "title", "issues", "config", "options", "config_subentries", "selector",
            "services", "triggers", "conditions", "device_automation", "application_credentials", "mfa_setup",
            "config_panel", "integration_category", "integration_connectivity", "exceptions",
        ])
        // Every category the dashboards read is one the intent asks for.
        for category in FrontendTranslationCategory.allCases {
            #expect(DashboardTranslationCategory(rawValue: category.rawValue) != nil)
        }
    }

    @Test(arguments: [
        ("POST", "services/homeassistant/restart", "{}"),
        ("POST", "config/config_entries/flow", "[]"),
    ])
    func theIntentRefusesWhatIsNotAFlowsRequest(method: String, path: String, body: String) async {
        let intent = DataEntryFlowAppIntent()
        intent.serverId = "server"
        intent.method = method
        intent.path = path
        intent.bodyJSON = body
        await #expect(throws: ShortcutAppIntentError.self) {
            try await intent.perform()
        }
    }
}
