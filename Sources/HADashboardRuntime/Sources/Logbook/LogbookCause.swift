import Foundation
import HAKit

/// What caused an entry of the logbook, as the frontend works it out from the entry's context:
/// `computeLogbookCause`. A person who did it comes first, then what the context names: an
/// automation or a script that ran, an action that was called, another entity that changed.
///
/// An automation's own entries, whose cause is read out of their `source` text, are not worked
/// out here: they have none.
public struct LogbookCause: Equatable, Sendable {
    public let kind: LogbookCauseKind
    public let name: String
    /// The integration an action belongs to, whose icon stands for the cause.
    public let domain: String?

    public init(kind: LogbookCauseKind, name: String, domain: String? = nil) {
        self.kind = kind
        self.name = name
        self.domain = domain
    }

    /// - Parameters:
    ///   - entry: an entry as the server's logbook sends it.
    ///   - userNames: the people the home knows, by the id of their user.
    ///   - entityName: what an entity is called, `nil` for one the home does not have.
    ///   - domainName: what an integration is called.
    public init?(
        entry: HADashboardValue,
        userNames: [String: String],
        entityName: (String) -> String?,
        domainName: (String) -> String
    ) {
        let text: (String) -> String? = { key in
            entry[key]?.stringValue.flatMap { $0.isEmpty ? nil : $0 }
        }
        if let userId = text("context_user_id"), let name = userNames[userId] {
            self.init(kind: .user, name: name)
            return
        }
        let eventType = text("context_event_type")
        let contextEntityId = text("context_entity_id")
        if eventType == "automation_triggered" || eventType == "script_started",
           let name = contextEntityId.flatMap(entityName) ?? text("context_name") {
            self.init(kind: eventType == "script_started" ? .script : .automation, name: name)
            return
        }
        if eventType == "call_service", let domain = text("context_domain") {
            self.init(kind: .integration, name: domainName(domain), domain: domain)
            return
        }
        if text("context_state") != nil, let contextEntityId,
           let name = entityName(contextEntityId) ?? text("context_entity_id_name") {
            self.init(kind: .state, name: name)
            return
        }
        if let name = text("context_name") {
            self.init(kind: .integration, name: name, domain: text("context_domain"))
            return
        }
        return nil
    }

    /// The letters a person is drawn by: the first of each of their first three names, as the
    /// frontend's `computeUserInitials`.
    public static func initials(of name: String) -> String {
        let words = name.trimmingCharacters(in: .whitespaces).split(separator: " ", omittingEmptySubsequences: false)
        guard !name.isEmpty else {
            return "?"
        }
        return words.prefix(3).map { String($0.prefix(1)) }.joined()
    }

    /// The people of a home by the id of their user, read from the `person` entities: what the
    /// frontend's logbook names users from before it asks the server for the rest.
    public static func userNames(in entities: some Sequence<HAEntity>) -> [String: String] {
        var names: [String: String] = [:]
        for entity in entities where Domain(entityId: entity.entityId) == .person {
            let attributes = entity.attributes.dictionary
            if let userId = attributes["user_id"] as? String, let name = attributes["friendly_name"] as? String {
                names[userId] = name
            }
        }
        return names
    }
}
