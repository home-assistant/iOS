import AppIntents
import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The REST paths the system's pages reach: the log file, the Supervisor's logs, an entity's state,
/// what listens to events, a backup's upload and an integration's entry, each with its own method, written as the pages
/// write them and no other way.
struct SystemPagesEndpointTests {
    @Test func theEndpointsAreTheOnesThePagesReach() {
        #expect(SystemPagesEndpoint.allCases.map(\.rawValue) == [
            "error_log", "supervisor_log", "set_state", "event_listeners", "upload_backup", "delete_config_entry",
        ])
        #expect(SystemPagesEndpoint.allCases.map(\.method) == ["GET", "GET", "POST", "GET", "POST", "DELETE"])
        #expect(SystemPagesEndpoint.allCases.filter(\.answersText) == [.errorLog, .supervisorLog])
        #expect(SystemPagesEndpoint.allCases.filter(\.takesFile) == [.uploadBackup])
        #expect(SystemPagesEndpoint.stateFields == ["state", "attributes"])
    }

    @Test func everyRESTRequestOfThePagesIsAnEndpoint() throws {
        for request in SystemPagesServerRequest.restSamples {
            guard case let .rest(method, path) = request.call.transport else {
                Issue.record("\(request) is not sent over REST")
                continue
            }
            let match = try #require(SystemPagesEndpoint.request(method: method.rawValue, path: path), "\(path)")
            #expect(match.endpoint.answersText == request.call.answersText, "\(path)")
            #expect(match.endpoint.takesFile == (request.call.upload != nil), "\(path)")
            #expect(!match.components.isEmpty)
        }
    }

    @Test func aPathIsSplitIntoItsComponentsAndItsQuery() throws {
        let log = try #require(SystemPagesEndpoint.request(method: "GET", path: "/api/error_log"))
        #expect(log.endpoint == .errorLog)
        #expect(log.components == ["error_log"])
        #expect(log.query.isEmpty)

        let app = try #require(
            SystemPagesEndpoint.request(method: "GET", path: "/api/hassio/addons/core_ssh/logs/boots/-1?lines=500")
        )
        #expect(app.endpoint == .supervisorLog)
        #expect(app.components == ["hassio", "addons", "core_ssh", "logs", "boots", "-1"])
        #expect(app.query == [URLQueryItem(name: "lines", value: "500")])

        let core = try #require(SystemPagesEndpoint.request(method: "GET", path: "/api/hassio/core/logs?lines=100"))
        #expect(core.components == ["hassio", "core", "logs"])

        let state = try #require(SystemPagesEndpoint.request(method: "POST", path: "/api/states/sensor.outside_2"))
        #expect(state.endpoint == .setState)
        #expect(state.components == ["states", "sensor.outside_2"])

        let events = try #require(SystemPagesEndpoint.request(method: "GET", path: "/api/events"))
        #expect(events.endpoint == .eventListeners)
        #expect(events.components == ["events"])

        let entry = try #require(
            SystemPagesEndpoint.request(method: "DELETE", path: "/api/config/config_entries/entry/01JENTRY")
        )
        #expect(entry.endpoint == .deleteConfigEntry)
        #expect(entry.components == ["config", "config_entries", "entry", "01JENTRY"])
    }

    /// A location is called whatever its integration calls it.
    @Test func aBackupIsUploadedToTheLocationsItsPathNames() throws {
        let agents = ["backup.local", "onedrive.Tom & Kim+1", "webdav.a/b?c=d#é"]
        let call = SystemPagesServerRequest.uploadBackup(BackupUpload(
            file: URL(fileURLWithPath: "/a.tar"),
            agentIds: agents
        ))
        .call
        guard case let .rest(method, path) = call.transport else {
            Issue.record("A backup is not uploaded over REST")
            return
        }
        let upload = try #require(SystemPagesEndpoint.request(method: method.rawValue, path: path))
        #expect(upload.endpoint == .uploadBackup)
        #expect(upload.components == ["backup", "upload"])
        #expect(upload.query == agents.map { URLQueryItem(name: "agent_id", value: $0) })
    }

    @Test(arguments: [
        ("POST", "/api/error_log"), ("GET", "/api/states/sensor.outside"), ("DELETE", "/api/states/sensor.outside"),
        ("POST", "/api/hassio/core/logs?lines=100"), ("GET", "/api/error_log?x=1"), ("GET", "/api/error_log/"),
        ("GET", "/api/hassio/core/logs"), ("GET", "/api/hassio/core/logs?lines="),
        ("GET", "/api/hassio/core/logs?lines=1e3"), ("GET", "/api/hassio/core/logs?x=1"),
        ("GET", "/api/hassio/core/logs?lines=100&x=1"), ("GET", "/api/hassio/core/logs?lines=1000000"),
        ("GET", "/api/hassio/core/logs/boots/x?lines=100"), ("GET", "/api/hassio/core/logs/boots/-1/x?lines=100"),
        ("GET", "/api/hassio/addons/addons/logs?lines=100"), ("GET", "/api/hassio?lines=100"),
        ("GET", "/api/hassio/addons/logs?lines=100"), ("GET", "/api/hassio/addons/a/b/logs?lines=100"),
        ("GET", "/api/hassio/../config/logs?lines=100"), ("GET", "/api/hassio/core/info?lines=100"),
        ("GET", "/api/hassio/backups/abc/download?lines=100"), ("POST", "/api/states"), ("POST", "/api/states/"),
        ("POST", "/api/states/sensor"), ("POST", "/api/states/sensor.a.b"), ("POST", "/api/states/Sensor.Outside"),
        ("POST", "/api/states/sensor.out%2Fside"), ("POST", "/api/states/sensor.outside?x=1"),
        ("POST", "/api/states/sensor.outside/x"), ("POST", "/api/services/homeassistant/restart"),
        ("POST", "/api/config/core/check_config"), ("GET", "error_log"), ("GET", "/error_log"),
        ("GET", "/api//error_log"), ("GET", "/api/error_log#x"), ("GET", "/api/"), ("GET", ""),
        ("POST", "/api/events"), ("GET", "/api/events?x=1"), ("GET", "/api/events/state_changed"),
        ("POST", "/api/backup/upload"), ("POST", "/api/backup/upload?"), ("POST", "/api/backup/upload?agent_id="),
        ("POST", "/api/backup/upload?agent_id=a&password=x"), ("POST", "/api/backup/upload?agent_id=a#x"),
        ("POST", "/api/backup/upload/x?agent_id=a"), ("GET", "/api/backup/upload?agent_id=a"),
        ("GET", "/api/config/config_entries/entry/01JENTRY"), ("DELETE", "/api/config/config_entries/entry"),
        ("DELETE", "/api/config/config_entries/entry/"), ("DELETE", "/api/config/config_entries/entry/a%2Fb"),
        ("DELETE", "/api/config/config_entries/entry/01JENTRY?x=1"), ("DELETE", "/api/config/config_entries/flow/abc"),
        ("DELETE", "/api/config/config_entries/entry/01JENTRY/reload"),
    ])
    func noOtherRequestIsSent(method: String, path: String) {
        #expect(SystemPagesEndpoint.request(method: method, path: path) == nil)
    }

    @Test func aStateIsSentAsItsTextAndItsAttributesAlone() throws {
        let body = { SystemPagesRESTAppIntent.body(for: .setState, bodyJSON: $0) }
        let sent = try #require(body(#"{"state":"21","attributes":{"unit_of_measurement":"°C"}}"#))
        #expect(sent?["state"] as? String == "21")
        #expect((sent?["attributes"] as? [String: Any])?["unit_of_measurement"] as? String == "°C")
        #expect(body(#"{"state":"21"}"#) == nil)
        #expect(body(#"{"state":21,"attributes":{}}"#) == nil)
        #expect(body(#"{"state":"21","attributes":[]}"#) == nil)
        #expect(body(#"{"state":"21","attributes":{},"force_update":true}"#) == nil)
        #expect(body("[]") == nil)
        #expect(body("") == nil)
    }

    @Test func nothingButAStateIsSentABody() throws {
        for endpoint in SystemPagesEndpoint.allCases where endpoint != .setState {
            let body = try #require(SystemPagesRESTAppIntent.body(for: endpoint, bodyJSON: #"{"state":"x"}"#))
            #expect(body == nil)
        }
    }

    // MARK: - The file of an upload

    @Test func aBackupIsUploadedFromWhereItIs() throws {
        let url = URL(fileURLWithPath: "/tmp/night.tar")
        let upload = try #require(SystemPagesRESTAppIntent.upload(
            for: .uploadBackup,
            file: IntentFile(fileURL: url, filename: "night.tar"),
            contentType: BackupUpload.contentType
        ))
        #expect(upload == HomeAssistantRESTClient.FormUpload(
            file: url,
            fileName: "night.tar",
            contentType: "application/x-tar"
        ))
    }

    @Test func anUploadWithoutABackupOnTheDeviceIsRefused() {
        let backup = IntentFile(fileURL: URL(fileURLWithPath: "/tmp/night.tar"), filename: "night.tar")
        let inMemory = IntentFile(data: Data([1]), filename: "night.tar")
        let upload = SystemPagesRESTAppIntent.upload
        #expect(upload(.uploadBackup, nil, "application/x-tar") == nil)
        #expect(upload(.uploadBackup, inMemory, "application/x-tar") == nil)
        #expect(upload(.uploadBackup, backup, nil) == nil)
        #expect(upload(.uploadBackup, backup, "text/html") == nil)
    }

    @Test func nothingButAnUploadIsSentAFile() throws {
        let backup = IntentFile(fileURL: URL(fileURLWithPath: "/tmp/night.tar"), filename: "night.tar")
        for endpoint in SystemPagesEndpoint.allCases where !endpoint.takesFile {
            let upload = try #require(SystemPagesRESTAppIntent.upload(for: endpoint, file: nil, contentType: nil))
            #expect(upload == nil)
            #expect(SystemPagesRESTAppIntent.upload(for: endpoint, file: backup, contentType: nil) == nil)
            #expect(SystemPagesRESTAppIntent.upload(for: endpoint, file: nil, contentType: "text/html") == nil)
        }
    }

    @Test func anEntityIdIsADomainAndAnObjectId() {
        #expect(SystemPagesEndpoint.isEntityId("sensor.outside_2"))
        #expect(!SystemPagesEndpoint.isEntityId("sensor."))
        #expect(!SystemPagesEndpoint.isEntityId(".outside"))
        #expect(!SystemPagesEndpoint.isEntityId("sensor.out-side"))
        #expect(!SystemPagesEndpoint.isEntityId("sensor/outside"))
    }
}
