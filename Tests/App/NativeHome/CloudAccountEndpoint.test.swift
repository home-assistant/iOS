import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// Home Assistant Cloud's account forms post to three paths, each with its own fields and nothing beside them.
struct CloudAccountEndpointTests {
    @Test func theEndpointsAndTheirFieldsAreNamedAsTheServerNamesThem() {
        #expect(CloudAccountEndpoint.allCases.map(\.rawValue) == [
            "cloud/login", "cloud/register_auto_login", "cloud/forgot_password",
        ])
        #expect(CloudAccountEndpoint.Field.allCases.map(\.rawValue) == [
            "email", "password", "code", "check_connection",
        ])
        #expect(CloudAccountEndpoint.register.pathComponents == ["cloud", "register_auto_login"])
    }

    @Test func everyFormOfTheKitsHasItsEndpointWithItsFields() throws {
        var endpoints: Set<CloudAccountEndpoint> = []
        for request in VoiceServerRequest.cloudAccountSamples {
            let endpoint = try #require(
                CloudAccountEndpoint.endpoint(method: request.method?.rawValue, path: request.path)
            )
            let body = try #require(request.data.anyValue as? [String: Any])
            #expect(endpoint.allows(body: body), "\(endpoint.rawValue)")
            endpoints.insert(endpoint)
        }
        #expect(endpoints == Set(CloudAccountEndpoint.allCases))
    }

    @Test(arguments: [
        ("GET", "cloud/login"), ("post", "cloud/login"), ("POST", "/cloud/login"), ("POST", "cloud/login?a=1"),
        ("POST", "cloud/logout"), ("POST", "cloud/register"), ("POST", "tts_get_url"), ("POST", nil),
        (nil, "cloud/login"),
    ] as [(String?, String?)])
    func nothingElseIsAnEndpoint(method: String?, path: String?) {
        #expect(CloudAccountEndpoint.endpoint(method: method, path: path) == nil)
    }

    @Test func aSignInHasAnAddressAndOneSecret() {
        let endpoint = CloudAccountEndpoint.login
        #expect(endpoint.allows(body: ["email": "a", "password": "b"]))
        #expect(endpoint.allows(body: ["email": "a", "code": "1", "check_connection": false]))
        #expect(!endpoint.allows(body: ["email": "a"]))
        #expect(!endpoint.allows(body: ["password": "b"]))
        #expect(!endpoint.allows(body: ["email": "a", "password": "b", "code": "1"]))
        #expect(!endpoint.allows(body: ["email": "a", "password": 1]))
        #expect(!endpoint.allows(body: ["email": 1, "password": "b"]))
        #expect(!endpoint.allows(body: ["email": "a", "password": "b", "check_connection": "yes"]))
        #expect(!endpoint.allows(body: ["email": "a", "password": "b", "token": "c"]))
    }

    @Test func aNewAccountHasAPasswordAndAForgottenOneAnAddressAlone() {
        #expect(CloudAccountEndpoint.register.allows(body: ["email": "a", "password": "b"]))
        #expect(!CloudAccountEndpoint.register.allows(body: ["email": "a"]))
        #expect(!CloudAccountEndpoint.register.allows(body: ["email": "a", "code": "1"]))
        #expect(!CloudAccountEndpoint.register.allows(body: ["email": "a", "password": "b", "check_connection": true]))
        #expect(CloudAccountEndpoint.forgotPassword.allows(body: ["email": "a"]))
        #expect(!CloudAccountEndpoint.forgotPassword.allows(body: ["email": "a", "password": "b"]))
        #expect(!CloudAccountEndpoint.forgotPassword.allows(body: [:]))
    }
}
