import Foundation
import HADashboardKit
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// What the dashboards' pages ask of the server: each request goes out as its own command with
/// its own fields, nulls included, once when it changes something, and comes back as the server's
/// reply or as what the server said went wrong.
///
/// `.isolatedEnvironment`: the server and its API are installed per test.
@Suite(.isolatedEnvironment)
@MainActor
struct DashboardServerClientDashboardsTests {
    @Test func everyRequestIsSentAsItsCommandWithItsFields() async throws {
        let stub = DashboardTestServer.install(respond: { request in
            .success(HAData(value: ["command": request.type.command]))
        })
        for request in DashboardsServerRequest.samples {
            let reply = try await stub.client.dashboards(request).get()
            #expect(reply["command"] == .string(request.command), "\(request.command)")
            let sent = try #require(stub.connection.sent.last)
            #expect(sent.type.command == request.command)
            // Field for field, a `null` among them.
            let fields = try #require(request.sentFields)
            #expect(NSDictionary(dictionary: sent.data) == NSDictionary(dictionary: fields), "\(request.command)")
            // A change is sent once: it is not sent again when the connection comes back.
            #expect(sent.shouldRetry == !request.changesServer, "\(request.command)")
        }
        #expect(stub.sentCommands.count == DashboardsServerRequest.samples.count)
    }

    /// The nulls the pages send on purpose reach the server as nulls.
    @Test func aNullIsSentAsNull() async throws {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })

        _ = await stub.client.dashboards(.dashboardConfig(urlPath: nil, force: false))
        let overview = try #require(stub.sentData(.dashboardConfiguration))
        #expect(overview["url_path"] is NSNull)
        #expect(overview["force"] as? Bool == false)

        _ = await stub.client.dashboards(.updatePanel(urlPath: "energy", .reset))
        let panel = try #require(stub.sentData(.updatePanel))
        #expect(panel["title"] is NSNull)
        #expect(panel["show_in_sidebar"] is NSNull)
        #expect(panel["url_path"] as? String == "energy")

        // No kind of statistic asked for is no field at all: the server refuses a null there.
        _ = await stub.client.dashboards(.statisticIds(type: nil))
        let statistics = try #require(stub.sentData(.statisticIds))
        #expect(statistics.isEmpty)
    }

    @Test func aRequestTheServerAnswersNothingToIsNull() async throws {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        let reply = try await stub.client.dashboards(.deleteDashboard(id: "abc")).get()
        #expect(reply == .null)
    }

    @Test func whatNoPageSendsIsNotSent() async {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        for request in DashboardsServerRequest.unsentSamples {
            let result = await stub.client.dashboards(request)
            #expect((try? result.get()) == nil, "\(request.command)")
        }
        #expect(stub.sentCommands.isEmpty)
    }

    /// The editor saves the whole of what it read: what the server stores comes to it as it is.
    @Test func aStoredConfigurationKeepsItsNulls() async throws {
        let stored: [String: Any] = [
            "title": NSNull(),
            "views": [["path": "a", "cards": [["type": "tile", "name": NSNull(), "columns": 2, "wide": true]]]],
        ]
        let stub = DashboardTestServer.install(respond: { _ in .success(HAData(value: stored)) })

        let raw = try await stub.client.rawDashboardConfiguration(urlPath: "dashboard-garden").get()

        #expect(raw as? NSDictionary == NSDictionary(dictionary: stored))
        let sent = try #require(stub.sentData(.dashboardConfiguration))
        #expect(sent["url_path"] as? String == "dashboard-garden")
        #expect(sent["force"] as? Bool == true)

        _ = await stub.client.rawDashboardConfiguration(urlPath: nil)
        #expect(stub.sentData(.dashboardConfiguration)?["url_path"] is NSNull)
    }

    /// What was kept on the way in is kept on the way out.
    @Test func aSavedConfigurationKeepsItsNulls() async throws {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        let stored: [String: Any] = ["title": NSNull(), "views": [["badges": NSNull(), "path": "a"]]]

        _ = await stub.client.dashboards(
            .saveDashboardConfig(urlPath: nil, config: HADashboardValue(preserving: stored))
        )

        let sent = try #require(stub.sentData(.saveDashboardConfiguration))
        #expect(sent["config"] as? NSDictionary == NSDictionary(dictionary: stored))
    }

    @Test func aConfigurationThatIsNotStoredSaysSoToTheEditor() async {
        let stub = DashboardTestServer.install(respond: { _ in
            .failure(.external(.init(code: "config_not_found", message: "No config found.")))
        })
        let result = await stub.client.rawDashboardConfiguration(urlPath: nil)
        guard case let .failure(error) = result else {
            Issue.record("The server's refusal was taken for a configuration")
            return
        }
        #expect(error == DashboardPanelError(message: "No config found."))
    }

    /// A dashboard with nothing stored is known by what the server says of it.
    @Test func aDashboardWithNothingStoredSaysSo() async {
        let stub = DashboardTestServer.install(respond: { _ in
            .failure(.external(.init(code: "config_not_found", message: "No config found.")))
        })
        let result = await stub.client.dashboards(.dashboardConfig(urlPath: "dashboard-garden", force: false))
        #expect(result == .failure(DashboardPanelError(message: "No config found.")))
        guard case let .failure(error) = result else {
            return
        }
        #expect(DashboardTakeControl.isMissingConfig(error.message))
    }

    @Test func aRefusalComesBackInTheServersWords() {
        let refused = DashboardServerClient.dashboardsError(
            HAError.external(.init(code: "url_already_exists", message: "URL already exists"))
        )
        #expect(refused.message == "URL already exists")
        // Without words, the code is what there is to say.
        let wordless = DashboardServerClient.dashboardsError(HAError.external(.init(
            code: "unknown_error",
            message: ""
        )))
        #expect(wordless.message == "unknown_error")
        // A missing configuration said in words the pages do not know is handed over by its code.
        let reworded = DashboardServerClient.dashboardsError(
            HAError.external(.init(code: "config_not_found", message: "Nothing stored"))
        )
        #expect(reworded.message == "config_not_found")
        #expect(DashboardTakeControl.isMissingConfig(reworded.message))
        let timedOut = ShortcutAppIntentError(L10n.AppIntents.Error.timedOut(30))
        #expect(DashboardServerClient.dashboardsError(timedOut).message == timedOut.localizedDescription)
    }

    @Test func ofARefusedDashboardOrSetUpOnlyTheCommandIsLogged() {
        let refusal = HAError.external(.init(
            code: "invalid_format",
            message: "extra keys not allowed @ data['SECRET']"
        ))
        let save = DashboardServerClient.dashboardsFailureLog(.saveDashboardConfiguration, error: refusal)
        #expect(save == "Dashboard: lovelace/config/save failed")
        let setUp = DashboardServerClient.dashboardsFailureLog(.setupMFA, error: refusal)
        #expect(!setUp.contains("SECRET"))
        let other = DashboardServerClient.dashboardsFailureLog(.createLovelaceResource, error: refusal)
        #expect(other.contains("lovelace/resources/create"))
        #expect(other.contains("SECRET"))
    }
}
