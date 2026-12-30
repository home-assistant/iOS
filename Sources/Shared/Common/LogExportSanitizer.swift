import Foundation
import GRDB

/// Copies of the app's database and client events for an export of the logs. Neither passes through
/// the logs' formatter, so what is personal in them is replaced here, the way it is in a log's line.
public enum LogExportSanitizer {
    /// Columns that hold something personal, and what stands in for it in the copy.
    static let personalColumns: [GRDBDatabaseTable: [String: LogRedactionPlaceholder]] = [
        .locationHistory: [
            DatabaseTables.LocationHistory.latitude.rawValue: .latitude,
            DatabaseTables.LocationHistory.longitude.rawValue: .longitude,
        ],
        .appZone: [
            DatabaseTables.AppZone.latitude.rawValue: .latitude,
            DatabaseTables.AppZone.longitude.rawValue: .longitude,
            DatabaseTables.AppZone.ssidTrigger.rawValue: .ssid,
            DatabaseTables.AppZone.ssidFilter.rawValue: .ssid,
        ],
        .deviceRegistry: [
            DatabaseTables.DeviceRegistry.connections.rawValue: .hardwareAddress,
            DatabaseTables.DeviceRegistry.serialNumber.rawValue: .serialNumber,
            DatabaseTables.DeviceRegistry.configurationURL.rawValue: .redacted,
        ],
        .HACalendarEvent: [
            DatabaseTables.HACalendarEvent.summary.rawValue: .calendarEvent,
            DatabaseTables.HACalendarEvent.eventDescription.rawValue: .calendarEvent,
            DatabaseTables.HACalendarEvent.location.rawValue: .calendarEvent,
        ],
        .remindersSyncItemLink: [
            DatabaseTables.RemindersSyncItemLink.lastKnownTitle.rawValue: .reminder,
            DatabaseTables.RemindersSyncItemLink.lastKnownNotes.rawValue: .reminder,
        ],
        .remindersSyncHistoryEntry: [
            DatabaseTables.RemindersSyncHistoryEntry.details.rawValue: .reminder,
        ],
        .focusName: [
            DatabaseTables.FocusName.name.rawValue: .focusName,
        ],
    ]

    /// Columns that hold JSON, of which only the personal fields are replaced.
    /// The lists of items are among them: an item can hold what the person asks of Assist.
    static let jsonColumns: [GRDBDatabaseTable: [String]] = [
        .locationHistory: [DatabaseTables.LocationHistory.payload.rawValue],
        .serverInfoMirror: [DatabaseTables.ServerInfoMirror.serverInfoJSON.rawValue],
        .watchConfig: [DatabaseTables.WatchConfig.items.rawValue],
        .customWidget: [DatabaseTables.CustomWidget.items.rawValue],
        .carPlayConfig: [
            DatabaseTables.CarPlayConfig.quickAccessItems.rawValue,
            DatabaseTables.CarPlayConfig.tabFolders.rawValue,
        ],
        .appIconShortcutConfig: [DatabaseTables.AppIconShortcutConfig.items.rawValue],
        .macToolbarConfig: [DatabaseTables.MacToolbarConfig.items.rawValue],
    ]

    /// Writes a copy of `database` into `directory`, under the name of the app's own, with the
    /// personal columns replaced. A column left empty stays empty. A copy that could not be
    /// sanitized is not left behind, where an archive made of the directory would take it.
    public static func sanitizedCopy(ofDatabase database: DatabaseReader, in directory: URL) throws -> URL {
        let url = directory.appendingPathComponent(AppConstants.appGRDBFile.lastPathComponent)
        do {
            let copy = try DatabaseQueue(path: url.path)
            try database.backup(to: copy)
            try copy.write(sanitize)
            // What the replaced values leave behind in pages no longer used goes with them.
            try copy.vacuum()
            try copy.close()
        } catch {
            try? FileManager.default.removeItem(at: url)
            throw error
        }
        return url
    }

    private static func sanitize(_ db: Database) throws {
        for (table, columns) in personalColumns where try db.tableExists(table.rawValue) {
            for (column, placeholder) in columns {
                try db.execute(
                    sql: """
                    UPDATE "\(table.rawValue)" SET "\(column)" = ?
                    WHERE "\(column)" IS NOT NULL AND "\(column)" NOT IN ('', '[]')
                    """,
                    arguments: [placeholder.rawValue]
                )
            }
        }
        for (table, columns) in jsonColumns where try db.tableExists(table.rawValue) {
            for column in columns {
                let rows = try Row.fetchAll(
                    db,
                    sql: #"SELECT rowid, "\#(column)" FROM "\#(table.rawValue)" WHERE "\#(column)" IS NOT NULL"#
                )
                for row in rows {
                    let rowID: Int64 = row[0]
                    let json: String = row[1]
                    try db.execute(
                        sql: #"UPDATE "\#(table.rawValue)" SET "\#(column)" = ? WHERE rowid = ?"#,
                        arguments: [sanitizedJSON(json), rowID]
                    )
                }
            }
        }
    }

    /// Writes a copy of the log at `source` into `directory`, each line scrubbed again: a file
    /// written before a rule existed still holds what the rule takes out.
    public static func sanitizedCopy(ofLog source: URL, in directory: URL) throws -> URL {
        let url = directory.appendingPathComponent(source.lastPathComponent)
        try String(contentsOf: source, encoding: .utf8)
            .split(separator: "\n", omittingEmptySubsequences: false)
            .map { LogRedaction.scrub(String($0)) }
            .joined(separator: "\n")
            .write(to: url, atomically: true, encoding: .utf8)
        return url
    }

    /// Writes a copy of the client events at `source`, one JSON object a line, into `directory`.
    public static func sanitizedCopy(ofClientEvents source: URL, in directory: URL) throws -> URL {
        let url = directory.appendingPathComponent(source.lastPathComponent)
        try String(contentsOf: source, encoding: .utf8)
            .split(separator: "\n", omittingEmptySubsequences: false)
            .map { sanitizedJSON(String($0)) }
            .joined(separator: "\n")
            .write(to: url, atomically: true, encoding: .utf8)
        return url
    }

    /// A JSON text with its personal fields replaced. A text that is not JSON is scrubbed as a line
    /// of a log is.
    static func sanitizedJSON(_ text: String) -> String {
        guard let object = try? JSONSerialization.jsonObject(with: Data(text.utf8)),
              JSONSerialization.isValidJSONObject(object),
              let data = try? JSONSerialization.data(
                  withJSONObject: LogRedaction.scrubValues(in: object),
                  options: [.sortedKeys, .withoutEscapingSlashes]
              ) else {
            return LogRedaction.scrub(text)
        }
        return String(decoding: data, as: UTF8.self)
    }
}
