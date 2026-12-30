import Foundation
import GRDB
@testable import Shared
import SharedTesting
import Testing

/// The database and the client events of an export go in as copies with what is personal replaced.
/// The tests keep to a database and a directory of their own.
@Suite(.isolatedEnvironment)
struct LogExportSanitizerTests {
    private func makeDirectory() throws -> URL {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("log-export-sanitizer-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory
    }

    private func text(_ column: String, of table: String, in database: DatabaseQueue) throws -> String? {
        try database.read { try String.fetchOne($0, sql: #"SELECT "\#(column)" FROM "\#(table)""#) }
    }

    private func makeDatabase() throws -> DatabaseQueue {
        let database = try DatabaseQueue()
        for table in DatabaseQueue.tables() {
            try table.createIfNeeded(database: database)
        }
        try database.write { db in
            try db.execute(sql: """
            INSERT INTO locationHistory (id, "trigger", latitude, longitude, accuracy, payload, createdAt)
            VALUES ('one', 'Manual', 52.359998, 4.885219, 5,
                '{"gps":[52.359998,4.885219],"battery":100,"gps_accuracy":5}', '2026-12-30 15:25:08.135')
            """)
            try db.execute(sql: """
            INSERT INTO appZone (identifier, entityId, serverIdentifier, friendlyName, latitude, longitude, radius,
                trackingEnabled, enterNotification, exitNotification, inRegion, isPassive, ssidTrigger, ssidFilter)
            VALUES ('server/zone.office', 'zone.office', 'server', 'Office', 52.3383, 4.8722, 250, 1, 1, 1, 0, 0,
                '["Morgan Office"]', '[]')
            """)
            try db.execute(sql: """
            INSERT INTO serverInfoMirror (id, serverInfoJSON)
            VALUES ('server', '{"connectionInfo":{"externalURL":"https://my-home.example.org",
                "internalSSIDs":["Morgan Family"],"internalURL":"http://192.168.50.16:8123","useCloud":true},
                "name":"Home","settings":{"override_device_name":"Alex Morgan iPhone"}}')
            """)
            try db.execute(sql: """
            INSERT INTO deviceRegistry (serverId, deviceId, name, connections, serialNumber)
            VALUES ('server', 'device', 'Hallway lamp', '[["mac","aa:bb:cc:dd:ee:ff"]]', NULL)
            """)
            try db.execute(sql: "INSERT INTO focusName (id, name) VALUES ('one', 'Morgan family time')")
            try db.execute(sql: """
            INSERT INTO watchConfig (id, assist, items)
            VALUES ('watch-config', '{}', '[{"id":"prompt","serverId":"server","type":"assistPrompt",
                "assistPrompt":"is the Morgan garage open"}]')
            """)
        }
        return database
    }

    @Test func theCopyOfTheDatabaseHoldsNothingPersonal() throws {
        let directory = try makeDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let database = try makeDatabase()

        let url = try LogExportSanitizer.sanitizedCopy(ofDatabase: database, in: directory)

        #expect(url.lastPathComponent == AppConstants.appGRDBFile.lastPathComponent)
        // Nothing of what was replaced is left in the file, in a page no longer used either.
        let bytes = try String(decoding: Data(contentsOf: url), as: UTF8.self)
        for personal in ["4.885219", "Morgan", "my-home.example.org", "192.168.50.16", "aa:bb:cc"] {
            #expect(!bytes.contains(personal), "\(personal)")
        }
        let copy = try DatabaseQueue(path: url.path)
        let latitude = try text("latitude", of: "locationHistory", in: copy)
        let longitude = try text("longitude", of: "locationHistory", in: copy)
        let payload = try text("payload", of: "locationHistory", in: copy)
        let trigger = try text("trigger", of: "locationHistory", in: copy)
        #expect(latitude == "<latitude>")
        #expect(longitude == "<longitude>")
        #expect(payload == #"{"battery":100,"gps":"<coordinates>","gps_accuracy":5}"#)
        // What tells how the update went stays.
        #expect(trigger == "Manual")

        let zoneLatitude = try text("latitude", of: "appZone", in: copy)
        let zoneLongitude = try text("longitude", of: "appZone", in: copy)
        let ssidTrigger = try text("ssidTrigger", of: "appZone", in: copy)
        let ssidFilter = try text("ssidFilter", of: "appZone", in: copy)
        let zoneName = try text("friendlyName", of: "appZone", in: copy)
        #expect(zoneLatitude == "<latitude>")
        #expect(zoneLongitude == "<longitude>")
        #expect(ssidTrigger == "<SSID>")
        // An empty list still says no network was set.
        #expect(ssidFilter == "[]")
        #expect(zoneName == "Office")

        let server = try text("serverInfoJSON", of: "serverInfoMirror", in: copy)
        let expectedServer = #"{"connectionInfo":{"externalURL":"<external URL>","internalSSIDs":["<SSID>"],"#
            + #""internalURL":"<internal URL>","useCloud":true},"name":"Home","#
            + #""settings":{"override_device_name":"<device name>"}}"#
        #expect(server == expectedServer)

        let connections = try text("connections", of: "deviceRegistry", in: copy)
        let serialNumber = try text("serialNumber", of: "deviceRegistry", in: copy)
        let deviceName = try text("name", of: "deviceRegistry", in: copy)
        #expect(connections == "<hardware address>")
        #expect(serialNumber == nil)
        #expect(deviceName == "Hallway lamp")

        let focusName = try text("name", of: "focusName", in: copy)
        let watchItems = try text("items", of: "watchConfig", in: copy)
        #expect(focusName == "<Focus name>")
        #expect(
            watchItems ==
                #"[{"assistPrompt":"<Assist request>","id":"prompt","serverId":"server","type":"assistPrompt"}]"#
        )
    }

    /// A copy that could not be sanitized must not stay where an archive of the directory takes it.
    @Test func aCopyThatCannotBeSanitizedIsNotLeftBehind() throws {
        let directory = try makeDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let database = try DatabaseQueue()
        // A table of this name without the columns the sanitizer replaces.
        try database.write { db in
            try db.execute(sql: "CREATE TABLE locationHistory (id TEXT, payload TEXT)")
            try db.execute(sql: #"INSERT INTO locationHistory VALUES ('one', '{"gps":[52.359998,4.885219]}')"#)
        }

        #expect(throws: (any Error).self) {
            try LogExportSanitizer.sanitizedCopy(ofDatabase: database, in: directory)
        }
        let left = try FileManager.default.contentsOfDirectory(atPath: directory.path)
        #expect(left.isEmpty)
    }

    /// A log written by a version without a rule still holds what the rule takes out.
    @Test func theCopyOfALogIsScrubbedAgain() throws {
        let directory = try makeDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let source = directory.appendingPathComponent("source", isDirectory: true)
            .appendingPathComponent("Home Assistant.txt")
        try FileManager.default.createDirectory(
            at: source.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        let lines = [
            #"10:00:00.000 [Info] > Location update payload: ["gps": [52.359998, 4.885219], "battery": 100]"#,
            "10:00:01.000 [Info] > updating sensors",
            "",
        ]
        try lines.joined(separator: "\n").write(to: source, atomically: true, encoding: .utf8)

        let url = try LogExportSanitizer.sanitizedCopy(ofLog: source, in: directory)

        #expect(url.lastPathComponent == "Home Assistant.txt")
        let copied = try String(contentsOf: url, encoding: .utf8).components(separatedBy: "\n")
        #expect(copied == [
            #"10:00:00.000 [Info] > Location update payload: ["gps": <coordinates>, "battery": 100]"#,
            "10:00:01.000 [Info] > updating sensors",
            "",
        ])
    }

    @Test func theAppsOwnDatabaseIsLeftAsItWas() throws {
        let directory = try makeDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let database = try makeDatabase()

        _ = try LogExportSanitizer.sanitizedCopy(ofDatabase: database, in: directory)

        let latitude = try database.read { try Double.fetchOne($0, sql: "SELECT latitude FROM locationHistory") }
        #expect(latitude == 52.359998)
    }

    @Test func theCopyOfTheClientEventsHoldsNothingPersonal() throws {
        let directory = try makeDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let source = directory.appendingPathComponent("source", isDirectory: true)
            .appendingPathComponent("clientEvents.json")
        try FileManager.default.createDirectory(
            at: source.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        let events = [
            #"{"type":"locationUpdate","text":"Updated location","jsonPayload":{"start_ssid":"Morgan Family","#
                + #""event":"locationChange([<+52.35999800,+4.88521900> +/- 5.00m])"}}"#,
            #"{"type":"locationUpdate","text":"Location update triggered by user","#
                + #""jsonPayload":{"gps":[52.359998,4.885219],"battery":100}}"#,
            "",
        ]
        try events.joined(separator: "\n").write(to: source, atomically: true, encoding: .utf8)

        let url = try LogExportSanitizer.sanitizedCopy(ofClientEvents: source, in: directory)

        #expect(url.lastPathComponent == "clientEvents.json")
        let lines = try String(contentsOf: url, encoding: .utf8).components(separatedBy: "\n")
        #expect(lines == [
            #"{"jsonPayload":{"event":"locationChange([<coordinates> +/- 5.00m])","start_ssid":"<SSID>"},"#
                + #""text":"Updated location","type":"locationUpdate"}"#,
            #"{"jsonPayload":{"battery":100,"gps":"<coordinates>"},"#
                + #""text":"Location update triggered by user","type":"locationUpdate"}"#,
            "",
        ])
    }

    @Test func clientEventsThatAreNotThereAreNotExported() throws {
        let directory = try makeDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let missing = directory.appendingPathComponent("missing", isDirectory: true)
            .appendingPathComponent("clientEvents.json")

        #expect(throws: (any Error).self) {
            try LogExportSanitizer.sanitizedCopy(ofClientEvents: missing, in: directory)
        }
    }

    /// A text that is not JSON, or only a value of it, is treated as a line of a log is.
    @Test(arguments: [
        ("moved to <+52.35999800,+4.88521900>", "moved to <coordinates>"),
        ("42", "42"),
        (#"["token","kept"]"#, #"["token","kept"]"#),
    ])
    func aTextThatIsNotAnObjectIsScrubbedAsALine(text: String, expected: String) {
        #expect(LogExportSanitizer.sanitizedJSON(text) == expected)
    }

    /// Every column named here exists: a name that does not would make the export fail.
    @Test func everyPersonalColumnIsAColumnOfItsTable() throws {
        let database = try makeDatabase()
        let tables = Set(LogExportSanitizer.personalColumns.keys).union(LogExportSanitizer.jsonColumns.keys)

        for table in tables {
            let columns = try database.read { try $0.columns(in: table.rawValue).map(\.name) }
            let named = Array((LogExportSanitizer.personalColumns[table] ?? [:]).keys)
                + (LogExportSanitizer.jsonColumns[table] ?? [])
            #expect(!columns.isEmpty, "\(table.rawValue)")
            #expect(Set(named).isSubset(of: columns), "\(table.rawValue)")
        }
    }
}
