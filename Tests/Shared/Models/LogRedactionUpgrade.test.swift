import Foundation
@testable import Shared
import SharedTesting
import Testing

/// Logs and client events from a version that left in what this one takes out are removed once.
/// The tests keep to a directory and a defaults suite of their own.
@Suite(.isolatedEnvironment)
struct LogRedactionUpgradeTests {
    private final class Fixture {
        let directory: URL
        let logs: URL
        let clientEvents: URL
        let suiteName = "log-redaction-upgrade-\(UUID().uuidString)"
        let defaults: UserDefaults

        init() throws {
            self.directory = FileManager.default.temporaryDirectory
                .appendingPathComponent("log-redaction-upgrade-\(UUID().uuidString)", isDirectory: true)
            self.logs = directory.appendingPathComponent("logs", isDirectory: true)
            self.clientEvents = directory.appendingPathComponent("clientEvents.json")
            self.defaults = try #require(UserDefaults(suiteName: suiteName))
            try FileManager.default.createDirectory(at: logs, withIntermediateDirectories: true)
            try writeFiles()
        }

        func writeFiles() throws {
            try Data("gps 52.359998".utf8).write(to: logs.appendingPathComponent("Home Assistant.txt"))
            try Data("gps 52.359998".utf8).write(to: logs.appendingPathComponent("2026.watch-logs.zip"))
            try Data("gps 52.359998".utf8).write(to: clientEvents)
        }

        var files: [String] {
            let logFiles = (try? FileManager.default.contentsOfDirectory(atPath: logs.path)) ?? []
            return (logFiles + (FileManager.default.fileExists(atPath: clientEvents.path) ? ["clientEvents.json"] : []))
                .sorted()
        }

        func upgrade(isEnabled: Bool = true, hasDefaults: Bool = true) {
            LogRedactionUpgrade.removeEarlierDiagnostics(
                isEnabled: isEnabled,
                defaults: hasDefaults ? defaults : nil,
                logsDirectory: logs,
                clientEventsFile: clientEvents
            )
        }

        deinit {
            defaults.removePersistentDomain(forName: suiteName)
            try? FileManager.default.removeItem(at: directory)
        }
    }

    private let everyFile = ["2026.watch-logs.zip", "Home Assistant.txt", "clientEvents.json"]

    @Test func whatAnEarlierVersionWroteIsRemovedOnce() throws {
        let fixture = try Fixture()

        fixture.upgrade()

        #expect(fixture.files.isEmpty)
        #expect(fixture.defaults.integer(forKey: LogRedactionUpgrade.versionKey) == LogRedactionUpgrade.version)

        // What this version writes afterwards stays.
        try fixture.writeFiles()
        fixture.upgrade()
        #expect(fixture.files == everyFile)
    }

    @Test func whereLogsAreNotRedactedNothingIsRemoved() throws {
        let fixture = try Fixture()

        fixture.upgrade(isEnabled: false)

        #expect(fixture.files == everyFile)
        // Nor is it noted as done: a build that redacts still has it to do.
        #expect(fixture.defaults.object(forKey: LogRedactionUpgrade.versionKey) == nil)
    }

    @Test func withoutAPlaceToNoteItNothingIsRemoved() throws {
        let fixture = try Fixture()

        fixture.upgrade(hasDefaults: false)

        #expect(fixture.files == everyFile)
    }

    /// What could not be removed, or even looked for, is not noted as removed: the next start
    /// tries again.
    @Test(arguments: [0o555, 0o000])
    func whatCannotBeRemovedIsTriedAgainAtTheNextStart(permissions: Int) throws {
        let fixture = try Fixture()
        try FileManager.default.setAttributes([.posixPermissions: permissions], ofItemAtPath: fixture.logs.path)

        fixture.upgrade()

        #expect(fixture.defaults.object(forKey: LogRedactionUpgrade.versionKey) == nil)

        try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: fixture.logs.path)
        fixture.upgrade()
        #expect(fixture.files.isEmpty)
        #expect(fixture.defaults.integer(forKey: LogRedactionUpgrade.versionKey) == LogRedactionUpgrade.version)
    }

    /// A first install has nothing to remove, and nothing to trip over.
    @Test func aFirstInstallOnlyNotesTheVersion() throws {
        let fixture = try Fixture()
        try FileManager.default.removeItem(at: fixture.logs)
        try FileManager.default.removeItem(at: fixture.clientEvents)

        fixture.upgrade()

        #expect(fixture.defaults.integer(forKey: LogRedactionUpgrade.versionKey) == LogRedactionUpgrade.version)
    }
}
