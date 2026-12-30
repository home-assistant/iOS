import HAKit

/// Both consumers of the database refresh share one response from /api/states.
struct AppDatabaseStates: HADataDecodable {
    let entities: [AppEntityMetadata]
    let calendars: [HAEntity]

    init(data: HAData) throws {
        guard case let .array(rows) = data else {
            throw HADataError.couldntTransform(key: "root")
        }

        var entities: [AppEntityMetadata] = []
        entities.reserveCapacity(rows.count)
        var calendars: [HAEntity] = []
        var seen = Set<String>(minimumCapacity: rows.count)
        for row in rows {
            do {
                let metadata = try AppEntityMetadata(data: row)
                // Calendars need their state and capabilities. Keep HAKit's domain-specific
                // validation for zones, too. An invalid row must not shadow a later valid one.
                let domain = metadata.domain
                let full = domain == "calendar" || domain == "zone" ? try HAEntity(data: row) : nil
                guard seen.insert(metadata.entityId).inserted else { continue }
                entities.append(metadata)
                if domain == "calendar", let full {
                    calendars.append(full)
                }
            } catch {
                // Match HAKit's lossy array decoding so a bad row doesn't drop the entire refresh.
                Current.Log.info("Skipping invalid entity in database refresh: \(error)")
            }
        }
        self.entities = entities
        self.calendars = calendars
    }
}
