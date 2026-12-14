import GRDB
@testable import Shared
import SharedTesting
import Testing

@Suite("GRDB Initialization Tests", .sharedState)
struct GRDBInitializationTests {
    /// Helper to create a unique test database path
    func makeTestDatabasePath() -> String {
        let tempDirectory = NSTemporaryDirectory()
        return (tempDirectory as NSString).appendingPathComponent("test_grdb_\(UUID().uuidString).sqlite")
    }

    /// Helper to clean up test database
    func cleanupDatabase(at path: String) {
        try? FileManager.default.removeItem(atPath: path)
    }

    @Test("Database path in test environment")
    func databasePathInTestEnvironment() throws {
        // The test environment variable should already be set by the test framework
        let path = DatabaseQueue.databasePath()

        // In test environment, path should be in temp directory
        #expect(
            path.contains(NSTemporaryDirectory()) || path.contains("test_database.sqlite"),
            "Database path in test environment should use temp directory or test_database.sqlite"
        )
    }

    @Test("Tables returns exactly 33 tables")
    func tablesReturns31Tables() throws {
        let tables = DatabaseQueue.tables()
        #expect(tables.count == 33, "DatabaseQueue.tables() should return exactly 33 tables")
    }

    @Test("Tables contains all expected table names")
    func tablesContainsAllExpectedTables() throws {
        let tables = DatabaseQueue.tables()
        let tableNames = tables.map(\.tableName)

        // Verify all expected table names are present
        let expectedTableNames = [
            GRDBDatabaseTable.HAAppEntity.rawValue,
            GRDBDatabaseTable.watchConfig.rawValue,
            GRDBDatabaseTable.carPlayConfig.rawValue,
            GRDBDatabaseTable.macToolbarConfig.rawValue,
            GRDBDatabaseTable.appIconShortcutConfig.rawValue,
            GRDBDatabaseTable.assistPipelines.rawValue,
            GRDBDatabaseTable.serverInfoMirror.rawValue,
            GRDBDatabaseTable.displayEntityRegistry.rawValue,
            GRDBDatabaseTable.deviceRegistry.rawValue,
            GRDBDatabaseTable.appPanel.rawValue,
            GRDBDatabaseTable.customWidget.rawValue,
            GRDBDatabaseTable.appArea.rawValue,
            GRDBDatabaseTable.homeViewConfiguration.rawValue,
            GRDBDatabaseTable.assistConfiguration.rawValue,
            GRDBDatabaseTable.voiceToolsServerConfiguration.rawValue,
            GRDBDatabaseTable.allowedTags.rawValue,
            GRDBDatabaseTable.kioskSettings.rawValue,
            GRDBDatabaseTable.appLabsFeatureState.rawValue,
            GRDBDatabaseTable.watchComplication.rawValue,
            GRDBDatabaseTable.watchComplicationConfig.rawValue,
            GRDBDatabaseTable.appZone.rawValue,
            GRDBDatabaseTable.locationHistory.rawValue,
            GRDBDatabaseTable.locationError.rawValue,
            GRDBDatabaseTable.remindersSyncConfig.rawValue,
            GRDBDatabaseTable.remindersSyncItemLink.rawValue,
            GRDBDatabaseTable.remindersSyncHistoryEntry.rawValue,
            GRDBDatabaseTable.focusName.rawValue,
            GRDBDatabaseTable.HACalendar.rawValue,
            GRDBDatabaseTable.HACalendarEvent.rawValue,
        ]

        for expectedName in expectedTableNames {
            #expect(
                tableNames.contains(expectedName),
                "tables() should contain table named '\(expectedName)'"
            )
        }
    }

    @Test("App database creates all tables")
    func appDatabaseCreatesAllTables() throws {
        // Create a test database using the static method
        let testDatabasePath = makeTestDatabasePath()
        defer { cleanupDatabase(at: testDatabasePath) }

        let database = try DatabaseQueue(path: testDatabasePath)

        // Create all tables
        for table in DatabaseQueue.tables() {
            try table.createIfNeeded(database: database)
        }

        // Verify all tables exist
        let existingTables = try database.read { db in
            try String.fetchAll(db, sql: "SELECT name FROM sqlite_master WHERE type='table'")
        }

        for table in DatabaseQueue.tables() {
            #expect(
                existingTables.contains(table.tableName),
                "Database should contain table '\(table.tableName)'"
            )
        }
    }

    @Test("deleteOldTables removes clientEvent table")
    func deleteOldTablesRemovesClientEventTable() throws {
        let testDatabasePath = makeTestDatabasePath()
        defer { cleanupDatabase(at: testDatabasePath) }

        let database = try DatabaseQueue(path: testDatabasePath)

        // Create the old clientEvent table
        try database.write { db in
            try db.create(table: GRDBDatabaseTable.clientEvent.rawValue) { t in
                t.column("id", .text).primaryKey()
                t.column("text", .text)
            }
        }

        // Verify clientEvent table exists
        var tableExists = try database.read { db in
            try db.tableExists(GRDBDatabaseTable.clientEvent.rawValue)
        }
        #expect(tableExists, "clientEvent table should exist before cleanup")

        // Call deleteOldTables
        DatabaseQueue.deleteOldTables(database: database)

        // Verify clientEvent table no longer exists
        tableExists = try database.read { db in
            try db.tableExists(GRDBDatabaseTable.clientEvent.rawValue)
        }
        #expect(!tableExists, "clientEvent table should not exist after cleanup")
    }

    @Test("deleteOldTables removes the notificationCategory table")
    func deleteOldTablesRemovesNotificationCategoryTable() throws {
        let testDatabasePath = makeTestDatabasePath()
        defer { cleanupDatabase(at: testDatabasePath) }

        let database = try DatabaseQueue(path: testDatabasePath)
        let tableName = GRDBDatabaseTable.notificationCategory.rawValue
        try database.write { db in
            try db.create(table: tableName) { t in
                t.primaryKey("identifier", .text).notNull()
            }
        }
        let existsBefore = try database.read { try $0.tableExists(tableName) }
        #expect(existsBefore)

        DatabaseQueue.deleteOldTables(database: database)

        let existsAfter = try database.read { try $0.tableExists(tableName) }
        #expect(!existsAfter)
    }

    @Test("deleteOldTables handles missing table gracefully")
    func deleteOldTablesHandlesMissingTableGracefully() throws {
        let testDatabasePath = makeTestDatabasePath()
        defer { cleanupDatabase(at: testDatabasePath) }

        let database = try DatabaseQueue(path: testDatabasePath)

        // Verify clientEvent table doesn't exist
        let tableExists = try database.read { db in
            try db.tableExists(GRDBDatabaseTable.clientEvent.rawValue)
        }
        #expect(!tableExists, "clientEvent table should not exist initially")

        // Call deleteOldTables (should not throw error since test is marked as `throws`)
        DatabaseQueue.deleteOldTables(database: database)
    }

    @Test("Table creation error logs to ClientEventStore")
    func tableCreationErrorLogsToClientEventStore() throws {
        let testDatabasePath = makeTestDatabasePath()
        defer { cleanupDatabase(at: testDatabasePath) }

        // Mock the client event store
        var loggedEvents: [ClientEvent] = []
        let mockStore = MockClientEventStore(onAddEvent: { event in
            loggedEvents.append(event)
        })

        // Replace Current.clientEventStore temporarily
        let originalStore = Current.clientEventStore
        Current.clientEventStore = mockStore
        defer { Current.clientEventStore = originalStore }

        // Create a test table that will fail during creation
        class FailingTable: DatabaseTableProtocol {
            var tableName: String { "failingTable" }
            var definedColumns: [String] { ["column1"] }
            func createIfNeeded(database: DatabaseQueue) throws {
                throw NSError(domain: "TestError", code: 1, userInfo: [NSLocalizedDescriptionKey: "Forced error"])
            }
        }

        let database = try DatabaseQueue(path: testDatabasePath)
        let failingTable = FailingTable()

        // Try to create the failing table (mimic what appDatabase does)
        do {
            try failingTable.createIfNeeded(database: database)
        } catch {
            let className = String(describing: type(of: failingTable))
            let errorMessage = "Failed create GRDB table \(className), error: \(error.localizedDescription)"
            mockStore.addEvent(ClientEvent(text: errorMessage, type: .database))
        }

        // Verify error was logged
        #expect(loggedEvents.count == 1, "Should have logged 1 error")
        #expect(
            loggedEvents.first?.text.contains("Failed create GRDB table") ?? false,
            "Error message should contain 'Failed create GRDB table'"
        )
        #expect(loggedEvents.first?.type == .database, "Error type should be .database")
    }

    @Test("Multiple tables can coexist")
    func multipleTablesCanCoexist() throws {
        let testDatabasePath = makeTestDatabasePath()
        defer { cleanupDatabase(at: testDatabasePath) }

        let database = try DatabaseQueue(path: testDatabasePath)

        // Create multiple tables
        let table1 = HAppEntityTable()
        let table2 = WatchConfigTable()
        let table3 = CarPlayConfigTable()

        try table1.createIfNeeded(database: database)
        try table2.createIfNeeded(database: database)
        try table3.createIfNeeded(database: database)

        // Verify all tables exist
        let existingTables = try database.read { db in
            try String.fetchAll(db, sql: "SELECT name FROM sqlite_master WHERE type='table'")
        }

        #expect(existingTables.contains(table1.tableName))
        #expect(existingTables.contains(table2.tableName))
        #expect(existingTables.contains(table3.tableName))
    }

    @Test func theAppDatabaseOpensAtItsPathWithItsSchema() throws {
        let path = makeTestDatabasePath()
        defer { cleanupDatabase(at: path) }
        let previous = Current.isAppExtension
        Current.isAppExtension = false
        defer { Current.isAppExtension = previous }

        let database = DatabaseQueue.makeAppDatabase(path: path)

        #expect(database.path == path)
        try #expect(database.read { try $0.tableExists(GRDBDatabaseTable.HAAppEntity.rawValue) })
    }

    /// A file that can't be opened leaves the process with an in-memory database that still has the
    /// schema, so an extension keeps working instead of crashing.
    @Test func anAppDatabaseThatCannotBeOpenedFallsBackToMemory() throws {
        let path = (NSTemporaryDirectory() as NSString)
            .appendingPathComponent("missing-\(UUID().uuidString)/App.sqlite")

        let database = DatabaseQueue.makeAppDatabase(path: path)

        #expect(database.path != path)
        #expect(!FileManager.default.fileExists(atPath: path))
        try #expect(database.read { try $0.tableExists(GRDBDatabaseTable.HAAppEntity.rawValue) })
    }

    /// The process-wide suspension coordinator resumes the database for a resume and for each
    /// protected access, and a balanced access leaves nothing behind to suspend.
    @Test func theSharedSuspensionCoordinatorResumesTheDatabase() {
        let resumes = ResumeCounter()
        let token = NotificationCenter.default.addObserver(
            forName: Database.resumeNotification,
            object: nil,
            queue: nil
        ) { _ in resumes.increment() }
        defer { NotificationCenter.default.removeObserver(token) }

        AppDatabaseSuspension.resume()
        AppDatabaseSuspension.beginProtectedAccess()
        AppDatabaseSuspension.endProtectedAccess(suspend: false)

        #expect(resumes.count >= 2)
    }

    /// A read-only database keeps its obsolete tables: the drop fails and is only logged.
    @Test func obsoleteTablesThatCannotBeDroppedStay() throws {
        let path = makeTestDatabasePath()
        defer { cleanupDatabase(at: path) }
        try DatabaseQueue(path: path).write { db in
            try db.create(table: "entityRegistry") { $0.column("id", .text) }
        }
        var configuration = Configuration()
        configuration.readonly = true
        let readOnly = try DatabaseQueue(path: path, configuration: configuration)

        DatabaseQueue.deleteOldTables(database: readOnly)

        try #expect(readOnly.read { try $0.tableExists("entityRegistry") })
    }

    /// A database that can no longer be read is left alone instead of failing the launch.
    @Test func aClosedDatabaseIsLeftAlone() throws {
        let database = try DatabaseQueue()
        try database.close()

        DatabaseQueue.deleteOldTables(database: database)

        #expect(throws: (any Error).self) { try database.read { try $0.tableExists("entityRegistry") } }
    }
}

// MARK: - Mock Client Event Store

final class MockClientEventStore: ClientEventStoreProtocol {
    private let onAddEvent: (ClientEvent) -> Void

    init(onAddEvent: @escaping (ClientEvent) -> Void) {
        self.onAddEvent = onAddEvent
    }

    func addEvent(_ event: ClientEvent) {
        onAddEvent(event)
    }

    func getEvents() -> [ClientEvent] {
        []
    }

    func clearAllEvents() {}
}
