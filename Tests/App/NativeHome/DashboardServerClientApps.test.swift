import Foundation
import HADashboardKit
import HAKit
@testable import HomeAssistant
import OHHTTPStubs
import OHHTTPStubsSwift
@testable import Shared
import SharedTesting
import Testing

/// What the Apps pages ask of the server: each request goes out as `supervisor/api` with the
/// endpoint, method, data and time limit the frontend sends, once when it changes something, or
/// over REST for an app's changelog, and comes back as the Supervisor's reply or what it said went
/// wrong. Nothing that is sent is logged.
///
/// `.sharedState`: HTTP stubs are process-wide, and the server and its API are installed per test.
@Suite(.sharedState)
@MainActor
struct DashboardServerClientAppsTests {
    private static let host = "apps-client.example.com"

    /// Every request of the pages that goes over the WebSocket, with what it is sent as.
    private static let samples: [(request: AppsServerRequest, fields: NSDictionary)] = [
        (.apps, ["endpoint": "/addons", "method": "get"]),
        (.jobs, ["endpoint": "/jobs/info", "method": "get"]),
        (.reloadStore, ["endpoint": "/store/reload", "method": "post", "timeout": NSNull()]),
        (.store, ["endpoint": "/store", "method": "get", "timeout": NSNull()]),
        (
            .install(slug: "core_ssh"),
            ["endpoint": "/addons/core_ssh/install", "method": "post", "timeout": NSNull()]
        ),
        (.app(slug: "core_ssh"), ["endpoint": "/addons/core_ssh/info", "method": "get"]),
        (.stats(slug: "core_ssh"), ["endpoint": "/addons/core_ssh/stats", "method": "get"]),
        (.validateOptions(slug: "core_ssh"), ["endpoint": "/addons/core_ssh/options/validate", "method": "post"]),
        (.start(slug: "core_ssh"), ["endpoint": "/addons/core_ssh/start", "method": "post", "timeout": NSNull()]),
        (.stop(slug: "core_ssh"), ["endpoint": "/addons/core_ssh/stop", "method": "post", "timeout": NSNull()]),
        (
            .restart(slug: "core_ssh"),
            ["endpoint": "/addons/core_ssh/restart", "method": "post", "timeout": NSNull()]
        ),
        (
            .rebuild(slug: "core_ssh"),
            ["endpoint": "/addons/core_ssh/rebuild", "method": "post", "timeout": NSNull()]
        ),
        (.uninstall(slug: "core_ssh", removesConfiguration: true), [
            "endpoint": "/addons/core_ssh/uninstall", "method": "post", "timeout": NSNull(),
            "data": ["remove_config": true],
        ]),
        (.uninstall(slug: "core_ssh", removesConfiguration: false), [
            "endpoint": "/addons/core_ssh/uninstall", "method": "post", "timeout": NSNull(),
            "data": ["remove_config": false],
        ]),
        (
            .setOption(slug: "core_ssh", .boot(.manual)),
            ["endpoint": "/addons/core_ssh/options", "method": "post", "data": ["boot": "manual"]]
        ),
        (
            .setOption(slug: "core_ssh", .boot(.auto)),
            ["endpoint": "/addons/core_ssh/options", "method": "post", "data": ["boot": "auto"]]
        ),
        (
            .setOption(slug: "core_ssh", .watchdog(true)),
            ["endpoint": "/addons/core_ssh/options", "method": "post", "data": ["watchdog": true]]
        ),
        (
            .setOption(slug: "core_ssh", .autoUpdate(false)),
            ["endpoint": "/addons/core_ssh/options", "method": "post", "data": ["auto_update": false]]
        ),
        (
            .setOption(slug: "core_ssh", .ingressPanel(true)),
            ["endpoint": "/addons/core_ssh/options", "method": "post", "data": ["ingress_panel": true]]
        ),
        (
            .setProtected(slug: "core_ssh", false),
            ["endpoint": "/addons/core_ssh/security", "method": "post", "data": ["protected": false]]
        ),
        (
            .setProtected(slug: "core_ssh", true),
            ["endpoint": "/addons/core_ssh/security", "method": "post", "data": ["protected": true]]
        ),
        (.audioHardware, ["endpoint": "/hardware/audio", "method": "get"]),
        (.validateOptions(slug: "core_ssh", options: ["password": "s3cret", "port": 22]), [
            "endpoint": "/addons/core_ssh/options/validate", "method": "post",
            "data": ["password": "s3cret", "port": 22],
        ]),
        (.setOptions(slug: "core_ssh", options: ["password": "s3cret", "port": 22]), [
            "endpoint": "/addons/core_ssh/options", "method": "post",
            "data": ["options": ["password": "s3cret", "port": 22]],
        ]),
        (
            .setOptions(slug: "core_ssh", options: nil),
            ["endpoint": "/addons/core_ssh/options", "method": "post", "data": ["options": NSNull()]]
        ),
        (.setNetwork(slug: "core_ssh", ports: ["22/tcp": 2222, "8080/tcp": nil]), [
            "endpoint": "/addons/core_ssh/options", "method": "post",
            "data": ["network": ["22/tcp": 2222, "8080/tcp": NSNull()]],
        ]),
        (
            .setNetwork(slug: "core_ssh", ports: nil),
            ["endpoint": "/addons/core_ssh/options", "method": "post", "data": ["network": NSNull()]]
        ),
        (.setAudio(slug: "core_ssh", input: "mic", output: nil), [
            "endpoint": "/addons/core_ssh/options", "method": "post",
            "data": ["audio_input": "mic", "audio_output": NSNull()],
        ]),
        (.repositories, ["endpoint": "/store/repositories", "method": "get", "timeout": NSNull()]),
        (.addRepository(url: "https://github.com/someone/apps"), [
            "endpoint": "/store/repositories", "method": "post", "timeout": NSNull(),
            "data": ["repository": "https://github.com/someone/apps"],
        ]),
        (.removeRepository(slug: "a0d7b954"), [
            "endpoint": "/store/repositories/a0d7b954", "method": "delete", "timeout": NSNull(),
        ]),
        (.registries, ["endpoint": "/docker/registries", "method": "get"]),
        (.addRegistry(login), [
            "endpoint": "/docker/registries", "method": "post",
            "data": ["registry.example.com:5000": ["username": "ada", "password": "s3cret"]],
        ]),
        (
            .removeRegistry(host: "registry.example.com:5000"),
            ["endpoint": "/docker/registries/registry.example.com:5000", "method": "delete"]
        ),
    ]

    private static let login = ContainerRegistryLogin(
        host: "registry.example.com:5000",
        username: "ada",
        password: "s3cret"
    )

    @Test func everyRequestIsSentAsTheSupervisorsCommandWithItsFields() async throws {
        let stub = DashboardTestServer.install(respond: { request in
            .success(HAData(value: ["endpoint": request.data["endpoint"] ?? ""]))
        })
        for sample in Self.samples {
            let reply = try await stub.client.apps(sample.request).get()
            #expect(reply["endpoint"]?.stringValue == sample.fields["endpoint"] as? String)
            let sent = try #require(stub.connection.sent.last)
            #expect(sent.type.command == "supervisor/api")
            // Field for field, as the pages give them: a `null` time limit as `null`.
            #expect(NSDictionary(dictionary: sent.data) == sample.fields, "\(sample.request)")
            // Only a reading (a `get`) is sent again when the connection comes back: a change is
            // sent once, and so is the one `post` that changes nothing (the options validated).
            #expect(sent.shouldRetry == (sample.fields["method"] as? String == "get"), "\(sample.request)")
            if sample.request.changesServer {
                #expect(!sent.shouldRetry, "\(sample.request)")
            }
            // The intent's own allowlist agrees with the kit about every call.
            #expect(AppsSupervisorEndpoint.allows(fields: sent.data), "\(sample.request)")
        }
        #expect(stub.sentCommands.count == Self.samples.count)
    }

    @Test func aRequestTheSupervisorAnswersNothingToIsNull() async throws {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        let reply = try await stub.client.apps(.start(slug: "core_ssh")).get()
        #expect(reply == .null)
    }

    @Test func aRefusedRequestSaysWhatTheSupervisorSaid() async {
        let stub = DashboardTestServer.install(respond: { _ in
            .failure(.external(.init(code: "unknown_error", message: "App core_ssh is not installed")))
        })
        let result = await stub.client.apps(.start(slug: "core_ssh"))
        #expect(result == .failure(DashboardPanelError(message: "App core_ssh is not installed")))
    }

    /// A slug that is none (a path of its own, a step out of its place) is not sent anywhere.
    @Test(arguments: ["../host", "core_ssh/../../host/reboot", "", "a b", "core_ssh?x=1"])
    func aRequestForWhatIsNoAppIsNotSent(slug: String) async {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        for request in [
            AppsServerRequest.app(slug: slug),
            .start(slug: slug),
            .changelog(slug: slug),
            .uninstall(slug: slug, removesConfiguration: true),
            .removeRepository(slug: slug),
            .removeRegistry(host: slug),
            .addRegistry(ContainerRegistryLogin(host: slug, username: "ada", password: "s3cret")),
        ] {
            let result = await stub.client.apps(request)
            #expect(result == .failure(DashboardPanelError(message: nil)), "\(request)")
        }
        #expect(stub.sentCommands.isEmpty)
    }

    @Test func theFieldsOfACallAreItsMessageWithoutTheType() {
        #expect(
            DashboardServerClient.appsFields(of: AppsServerRequest.stats(slug: "a").message)
                == ["endpoint": "/addons/a/stats", "method": "get"]
        )
        #expect(DashboardServerClient.appsFields(of: .rest(path: "hassio/addons/a/changelog")) == nil)
    }

    /// What is logged of a request names where it went and never what it carried.
    @Test func theLogNamesTheCallAndNotItsData() {
        let option = AppsServerRequest.setOption(slug: "core_ssh", .watchdog(true)).message
        #expect(DashboardServerClient.appsLogName(of: option) == "supervisor/api post /addons/core_ssh/options")
        #expect(
            DashboardServerClient.appsLogName(of: AppsServerRequest.changelog(slug: "core_ssh").message)
                == "GET hassio/addons/core_ssh/changelog"
        )
    }

    // MARK: - REST

    private func install() -> DashboardTestServer {
        var info = ServerInfo.fake()
        info.connection.set(address: URL(string: "http://\(Self.host):8123"), for: .external)
        return DashboardTestServer.install(serverInfo: info)
    }

    @Test func theChangelogIsItsText() async throws {
        let stub = install()
        var method: String?
        let descriptor = HTTPStubs.stubRequests(passingTest: { request in
            request.url?.host == Self.host && request.url?.path == "/api/hassio/addons/core_ssh/changelog"
        }, withStubResponse: { request in
            method = request.httpMethod
            return HTTPStubsResponse(data: Data("# Changelog\n\n## 1.1.0".utf8), statusCode: 200, headers: nil)
        })
        defer { HTTPStubs.removeStub(descriptor) }

        let changelog = try await stub.client.apps(.changelog(slug: "core_ssh")).get()

        #expect(changelog == .string("# Changelog\n\n## 1.1.0"))
        #expect(method == "GET")
        #expect(stub.sentCommands.isEmpty)
    }

    @Test func theDocumentationIsItsText() async throws {
        let stub = install()
        let descriptor = HTTPStubs.stubRequests(passingTest: { request in
            request.url?.host == Self.host && request.url?.path == "/api/hassio/addons/core_ssh/documentation"
        }, withStubResponse: { _ in
            HTTPStubsResponse(data: Data("# Terminal".utf8), statusCode: 200, headers: nil)
        })
        defer { HTTPStubs.removeStub(descriptor) }

        let documentation = try await stub.client.apps(.documentation(slug: "core_ssh")).get()

        #expect(documentation == .string("# Terminal"))
        #expect(stub.sentCommands.isEmpty)
    }

    /// An app's options can hold passwords: what is logged of saving them is where they went.
    @Test func theLogOfSavedOptionsNamesTheCallAlone() {
        let save = AppsServerRequest.setOptions(slug: "core_ssh", options: ["password": "s3cret"]).message
        let logged = DashboardServerClient.appsLogName(of: save)
        #expect(logged == "supervisor/api post /addons/core_ssh/options")
        #expect(!logged.contains("s3cret"))
        let validate = AppsServerRequest.validateOptions(slug: "core_ssh", options: ["password": "s3cret"]).message
        #expect(!DashboardServerClient.appsLogName(of: validate).contains("s3cret"))
    }

    /// A registry's login carries a password: neither the call's name nor the request, written into
    /// a log, says it.
    @Test func theLogOfARegistrysLoginNamesTheCallAlone() {
        let add = AppsServerRequest.addRegistry(Self.login)
        #expect(DashboardServerClient.appsLogName(of: add.message) == "supervisor/api post /docker/registries")
        #expect(!"\(add)".contains("s3cret"))
        #expect(!String(reflecting: add).contains("s3cret"))
    }

    @Test func aChangelogTheServerRefusesFails() async {
        let stub = install()
        let descriptor = HTTPStubs.stubRequests(passingTest: { request in
            request.url?.host == Self.host
        }, withStubResponse: { _ in
            HTTPStubsResponse(jsonObject: ["message": "App has no changelog"], statusCode: 404, headers: nil)
        })
        defer { HTTPStubs.removeStub(descriptor) }

        let result = await stub.client.apps(.changelog(slug: "core_ssh"))

        guard case .failure = result else {
            Issue.record("A refused changelog is no changelog")
            return
        }
    }

    // MARK: - Events

    @Test func theSupervisorsEventsAreFollowedUntilTheStreamIsLetGo() async {
        let stub = DashboardTestServer.install(
            respond: { _ in .success(.empty) },
            events: ["supervisor/subscribe": [["event": "addon", "slug": "core_ssh", "state": "started"]]]
        )
        var first: HADashboardValue?
        for await message in stub.client.appsEvents(.supervisorEvents) {
            first = message
            break
        }
        #expect(first == ["event": "addon", "slug": "core_ssh", "state": "started"])
        let sent = stub.connection.subscriptions.first { $0.type.command == "supervisor/subscribe" }
        #expect(sent != nil)
        #expect(sent?.data.isEmpty == true)
        // Following changes nothing: it is asked for again when the connection comes back.
        #expect(sent?.shouldRetry == true)
        #expect(DashboardServerClient.appsSubscriptions == [.supervisorEvents])
        #expect(DashboardServerSubscription.supervisorEvents.rawValue == "supervisor/subscribe")
        #expect(!DashboardServerSubscription.supervisorEvents.startsOnServer)
    }

    @Test func aServerThatRefusesTheEventsEndsTheStream() async {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        var messages: [HADashboardValue] = []
        for await message in stub.client.appsEvents(.supervisorEvents) {
            messages.append(message)
        }
        #expect(messages.isEmpty)
    }

    @Test func nothingIsFollowedOnAServerThatCannotBeReached() async {
        let client = DashboardServerClient(server: DashboardTestServer.installUnreachable())
        var messages: [HADashboardValue] = []
        for await message in client.appsEvents(.supervisorEvents) {
            messages.append(message)
        }
        #expect(messages.isEmpty)
    }
}
