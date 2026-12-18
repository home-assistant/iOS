import Foundation
import HAKit

/// A row of the activity page as the frontend's `computeLogbookItem` makes it of an entry of the
/// server's logbook: what it is about, what it says, where that is, and what caused it.
public struct LogbookRow: Equatable {
    /// `LogbookCategory`: an entity changing state, an automation or script running, or anything
    /// else an integration wrote.
    public enum Category: String, Sendable {
        case entity
        case automation
        case integration
    }

    public let category: Category
    public let entityId: String?
    /// The entity's state as the entry has it, for its colour and icon.
    public let state: String?
    public let subject: String
    public let value: String?
    /// Whether the value is a state rather than a message.
    public let valueIsState: Bool
    /// The area and device: "Kitchen ▸ Hue bulb".
    public let context: String?
    public let cause: LogbookCause?
    public let when: Date

    /// The domains whose state is the moment something happened, and what each did then
    /// (`localizeStateMessage`).
    static let momentDomains: [String: KeyPath<DashboardStrings, String>] = [
        "button": \.logbookPressed, "input_button": \.logbookPressed, "scene": \.logbookActivated,
        "tag": \.logbookScanned, "image": \.logbookUpdated, "notify": \.logbookSent,
        "wake_word": \.logbookDetected, "stt": \.logbookTranscribed, "tts": \.logbookSpoke,
        "conversation": \.logbookResponded, "ai_task": \.logbookRan, "infrared": \.logbookCommandSent,
        "radio_frequency": \.logbookCommandSent,
    ]
}

@MainActor
public extension LogbookRow {
    /// Makes the row of one of the server's entries.
    ///
    /// - Parameter userNames: the people of the home by the id of their user.
    init?(entry: HADashboardValue, context: DashboardContext, userNames: [String: String]) {
        guard let seconds = entry["when"]?.doubleValue else {
            return nil
        }
        let text: (String) -> String? = { key in entry[key]?.stringValue.flatMap { $0.isEmpty ? nil : $0 } }
        let entityId = text("entity_id")
        let state = entry["state"]?.stringValue
        let domain = text("domain") ?? entityId.map(DashboardEntityState.domain(of:))
        let entity = entityId.flatMap(context.states.entity)
        let strings = context.strings
        let presenter = context.presenter

        let category: Category = if entityId != nil, state != nil {
            .entity
        } else if domain == Domain.automation.rawValue || domain == Domain.script.rawValue {
            .automation
        } else {
            .integration
        }

        // What it is about: the entity's own name when it has one (its device then goes with
        // where it is), else its full name now, else what the entry calls it.
        let registry = entityId.flatMap { context.hass.entities[$0] }
        let ownName = registry?.hasEntityName == true ? registry?.name.flatMap { $0.isEmpty ? nil : $0 } : nil
        let subject = ownName
            ?? entityId.flatMap { id in entity.map { presenter.name(entityId: id, entity: $0) } }
            ?? text("name") ?? entityId ?? ""

        // What it says.
        var value: String?
        var valueIsState = true
        let message = text("message")
        if category == .entity, let entityId, let state {
            let entityDomain = DashboardEntityState.domain(of: entityId)
            if state == Domain.State.unknown.rawValue || state == Domain.State.unavailable.rawValue {
                value = presenter.stateName(state, domain: entityDomain)
            } else if entityDomain == "event" {
                value = entry["attributes"]?["event_type"]?.stringValue ?? strings.logbookEventDetected
            } else if let verb = Self.momentDomains[entityDomain] {
                value = strings[keyPath: verb]
            } else if let entity {
                value = presenter.stateName(state, of: entity)
            } else {
                value = state
            }
        } else if category == .automation, entityId != nil, Self.isRunMessage(message, domain: domain) {
            value = domain == Domain.automation.rawValue ? strings.logbookTriggered : strings.logbookRan
        } else if let message {
            valueIsState = false
            value = Self.message(message, naming: entityId, context: context)
        }

        // Where it is.
        var location: String?
        if let registry {
            let device = registry.deviceId.flatMap { context.hass.devices[$0] }
            let areaId = registry.areaId ?? device?.areaId
            let area = areaId.flatMap { id in context.hass.areas.first { $0.areaId == id }?.name }
            // The device only when the entity is named on its own; otherwise it is the subject.
            let deviceName = ownName != nil ? device?.displayName : nil
            let parts = [area, deviceName].compactMap { $0 }
            location = parts.isEmpty ? nil : parts.joined(separator: " ▸ ")
        }

        self.init(
            category: category,
            entityId: entityId,
            state: state,
            subject: subject,
            value: value,
            valueIsState: valueIsState,
            context: location,
            cause: Self.cause(of: entry, context: context, userNames: userNames, isRun: category == .automation),
            when: Date(timeIntervalSince1970: seconds)
        )
    }

    /// `computeRowCause`: an automation or script that ran it, else the person, else what the
    /// context says; for a run with no context, what its `source` says.
    private static func cause(
        of entry: HADashboardValue,
        context: DashboardContext,
        userNames: [String: String],
        isRun: Bool
    ) -> LogbookCause? {
        let entityName: (String) -> String? = { id in context.states.entity(id).map { context.presenter.name(
            entityId: id,
            entity: $0
        ) } }
        let contextCause = LogbookCause(
            entry: entry,
            userNames: [:],
            entityName: entityName,
            domainName: context.presenter.integrationName
        )
        if let contextCause, contextCause.kind == .automation || contextCause.kind == .script {
            return contextCause
        }
        if let userId = entry["context_user_id"]?.stringValue, let name = userNames[userId] {
            return LogbookCause(kind: .user, name: name)
        }
        if let contextCause {
            return contextCause
        }
        guard isRun, let source = entry["source"]?.stringValue else {
            return nil
        }
        return sourceCause(source, context: context, entityName: entityName)
    }

    /// What started a run, from the English phrase core writes as its source, in the frontend's
    /// order of prefixes.
    private static func sourceCause(
        _ source: String,
        context: DashboardContext,
        entityName: (String) -> String?
    ) -> LogbookCause? {
        let strings = context.strings
        let lowered = source.lowercased()
        for prefix in ["numeric state of", "state of"] where lowered.hasPrefix(prefix) {
            let entityId = source.dropFirst(prefix.count).trimmingCharacters(in: .whitespaces)
            return LogbookCause(kind: .state, name: entityName(entityId) ?? entityId)
        }
        if lowered.hasPrefix("event") {
            return LogbookCause(kind: .integration, name: strings.logbookManualEvent)
        }
        if lowered.hasPrefix("time") {
            return LogbookCause(kind: .scheduled, name: strings.logbookScheduled)
        }
        if lowered.hasPrefix("home assistant stopping") {
            return LogbookCause(kind: .homeassistant, name: strings.logbookHomeAssistantStopping)
        }
        if lowered.hasPrefix("home assistant starting") {
            return LogbookCause(kind: .homeassistant, name: strings.logbookHomeAssistantStarting)
        }
        return nil
    }

    /// A message with the first entity it names written by that entity's name, or nothing when
    /// that entity is the row's own (`_formatMessageWithPossibleEntity`).
    private static func message(_ message: String, naming rowEntityId: String?, context: DashboardContext) -> String {
        var words = message.split(separator: " ", omittingEmptySubsequences: false).map(String.init)
        for (index, word) in words.enumerated() {
            let candidate = word
                .trimmingCharacters(in: .punctuationCharacters.subtracting(CharacterSet(charactersIn: "._")))
            guard candidate.contains("."), let entity = context.states.entity(candidate) else {
                continue
            }
            if candidate == rowEntityId {
                return ""
            }
            words[index] = word.replacingOccurrences(
                of: candidate,
                with: context.presenter.name(entityId: candidate, entity: entity)
            )
            break
        }
        return words.joined(separator: " ")
    }

    /// Whether a run's message is core's own: an automation "triggered" (by anything), a script
    /// "started".
    private static func isRunMessage(_ message: String?, domain: String?) -> Bool {
        if domain == Domain.automation.rawValue {
            return message == nil || message == "triggered" || message?.hasPrefix("triggered by") == true
        }
        return message == "started"
    }

    /// The row's cause line: the phrase, and the name to write after it in the primary colour.
    func causePhrase(strings: DashboardStrings) -> (phrase: String, name: String?)? {
        guard let cause else {
            return nil
        }
        switch cause.kind {
        case .user: return (strings.logbookByUser(cause.name), nil)
        case .automation: return (strings.logbookByAutomation, cause.name)
        case .script: return (strings.logbookByScript, cause.name)
        case .state: return (strings.logbookByStateChange, cause.name)
        case .scheduled: return (strings.logbookScheduled, nil)
        case .homeassistant: return (cause.name, nil)
        case .integration: return (strings.logbookVia(cause.name), nil)
        }
    }
}
