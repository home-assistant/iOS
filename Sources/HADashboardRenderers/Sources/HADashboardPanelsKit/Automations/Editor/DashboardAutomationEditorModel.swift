import Foundation
import HADashboardUIKit
import SwiftUI

/// What an automation or script editor holds and does, without its views: the configuration as it
/// is being edited beside the one the server has, reading it, saving it under its id (a new one
/// under a new id), removing it, and taking control of a blueprint's configuration. The frontend's
/// `ha-automation-editor` and `ha-script-editor`.
@MainActor
final class DashboardAutomationEditorModel: ObservableObject {
    typealias Server = (AutomationsServerRequest) async -> Result<HADashboardValue, DashboardPanelError>

    enum Phase: Equatable {
        case loading
        /// The configuration could not be read, with what the server said.
        case failed(String?)
        case loaded
    }

    let kind: ConfigAutomationKind
    /// What it is open on; another one once the frontend's editor went on to it.
    private(set) var source: DashboardEditorSource
    private let server: Server
    /// Whether a script's object id is taken, for a new script named after it.
    var isScriptIdTaken: (String) -> Bool = { _ in false }
    /// The entity of a stored id, when the home has one: an automation's by its `id` attribute, a
    /// script's by its object id. One the server has no stored configuration for is shown from
    /// its entity, read-only.
    var entityIdOfStored: (String) -> String? = { _ in nil }
    /// The time a new automation's id is made of.
    var now: () -> Date = Date.init

    @Published private(set) var phase = Phase.loading
    @Published var config: AutomationEditorConfig
    /// The configuration as the server has it, which the one being edited is compared with.
    @Published private(set) var saved: AutomationEditorConfig
    /// The id it is stored under, once it is.
    @Published private(set) var id: String?
    @Published private(set) var isReadOnly = false
    @Published private(set) var isSaving = false
    /// What the server said when it refused to save, or to do what was asked.
    @Published var error: String?
    /// What `validate_config` finds wrong with the triggers, conditions and actions.
    @Published private(set) var problems: [String] = []
    /// The blueprints of the domain, for one made from a blueprint.
    @Published private(set) var blueprints: [Blueprint] = []
    /// The configuration made from a blueprint, kept while the one it becomes is previewed.
    @Published private(set) var blueprintConfig: AutomationEditorConfig?
    @Published private(set) var isDeleted = false
    /// The entity a stored id turned out to be of, when the server keeps its configuration
    /// somewhere it cannot be changed from here.
    private var readOnlyEntityId: String?

    init(kind: ConfigAutomationKind, source: DashboardEditorSource, server: @escaping Server) {
        self.kind = kind
        self.source = source
        self.server = server
        let empty = AutomationEditorConfig(kind: kind, value: .object([:]))
        self.config = empty
        self.saved = empty
        if case let .stored(id) = source {
            self.id = id
        }
    }

    private var domain: AutomationsItemDomain {
        kind == .script ? .script : .automation
    }

    /// Whether what is edited differs from what the server has; for a new one, from what an empty
    /// one starts as, so a copy has something to save from the start.
    var isDirty: Bool {
        !isReadOnly && config != saved
    }

    /// The entity of what is edited, once it has one.
    func entityId(in context: DashboardContext) -> String? {
        switch source {
        case let .readOnly(entityId):
            return entityId
        default:
            if let readOnlyEntityId {
                return readOnlyEntityId
            }
            guard let id else {
                return nil
            }
            if kind == .script {
                return "script.\(id)"
            }
            return context.states.snapshot.all.first { entity in
                entity.entityId.hasPrefix("automation.") && entity.attributes["id"] as? String == id
            }?.entityId
        }
    }

    func load() async {
        guard phase != .loaded else {
            return
        }
        switch source {
        case let .new(initial, _):
            config = .new(kind: kind, initial: initial)
            saved = .new(kind: kind)
            phase = .loaded
        case let .stored(id):
            switch await server(.config(kind: kind, id: id)) {
            case let .success(value):
                config = AutomationEditorConfig(kind: kind, value: value)
                saved = AutomationEditorConfig(kind: kind, value: value)
                saved.migratedDeprecated = false
                // A configuration whose deprecated options were replaced is not what the server has.
                if !config.migratedDeprecated {
                    saved = config
                }
                phase = .loaded
            case let .failure(failure):
                // One written in YAML has an entity and no stored configuration: the frontend
                // goes on to `/config/automation/show/<entity_id>`, which shows it read-only.
                if let entityId = entityIdOfStored(id), await loadReadOnly(entityId: entityId) == nil {
                    readOnlyEntityId = entityId
                } else {
                    phase = .failed(failure.message)
                }
            }
        case let .readOnly(entityId):
            if let message = await loadReadOnly(entityId: entityId) {
                phase = .failed(message.isEmpty ? nil : message)
            }
        }
        guard phase == .loaded else {
            return
        }
        if config.blueprint != nil {
            await loadBlueprints()
        } else if id != nil || isReadOnly {
            await validate()
        }
    }

    /// The page of the frontend's own editor for what is edited here.
    var webAddress: String {
        if let id {
            return AutomationsRoute.automationEditor(id: id).address
        }
        if case let .readOnly(entityId) = source {
            return AutomationsRoute.automationShow(entityId: entityId).address
        }
        return AutomationsRoute.automationEditor(id: nil).address
    }

    /// Starts over from what the server has, after the frontend's editor may have changed it, or
    /// saved a new one under an id of its own. What was being edited here is let go of.
    func reload(_ source: DashboardEditorSource) async {
        self.source = source
        if case let .stored(id) = source {
            self.id = id
        } else {
            id = nil
        }
        config = AutomationEditorConfig(kind: kind, value: .object([:]))
        saved = config
        readOnlyEntityId = nil
        blueprintConfig = nil
        isReadOnly = false
        error = nil
        problems = []
        phase = .loading
        await load()
    }

    /// Reads the configuration an entity runs (`automation/config`, `script/config`), which is
    /// shown and migrated at most. Answers with what the server said when it would not give it
    /// (empty when it said nothing), `nil` when it was read.
    private func loadReadOnly(entityId: String) async -> String? {
        switch await server(.stateConfig(domain: domain, entityId: entityId)) {
        case let .success(value):
            config = AutomationEditorConfig(kind: kind, value: value["config"] ?? .object([:]))
            saved = config
            isReadOnly = true
            phase = .loaded
            return nil
        case let .failure(failure):
            return failure.message ?? ""
        }
    }

    func loadBlueprints() async {
        if case let .success(value) = await server(.blueprints(domain: domain)) {
            blueprints = Blueprint.list(from: value, domain: domain)
        }
    }

    /// The blueprint the configuration uses, when the server has it.
    var blueprint: Blueprint? {
        config.blueprint.flatMap { use in blueprints.first { $0.path == use.path } }
    }

    /// Asks the server what is wrong with the lists as they are (`validate_config`).
    func validate() async {
        guard config.blueprint == nil, case let .success(value) = await server(config.validationRequest) else {
            return
        }
        problems = (value.objectValue ?? [:]).keys.sorted().compactMap { key in
            value[key]?["valid"]?.boolValue == false ? value[key]?["error"]?.stringValue : nil
        }
    }

    /// The id a new one is saved under: the time for an automation, a script's name as an object
    /// id nothing else has (`_computeEntityIdFromAlias`).
    func newId() -> String {
        let stamp = String(Int(now().timeIntervalSince1970 * 1000))
        guard kind == .script, let alias = config.alias else {
            return stamp
        }
        let slug = Self.slug(alias)
        guard !slug.isEmpty else {
            return stamp
        }
        var candidate = slug
        var suffix = 2
        while isScriptIdTaken(candidate) {
            candidate = "\(slug)_\(suffix)"
            suffix += 1
        }
        return candidate
    }

    /// A name as an object id: lowercase letters and digits, anything else an underscore.
    static func slug(_ text: String) -> String {
        let folded = text.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil).lowercased()
        let pieces = folded.unicodeScalars.split { scalar in
            !(("a" ... "z").contains(scalar) || ("0" ... "9").contains(scalar))
        }
        return pieces.map { String(String.UnicodeScalarView($0)) }.joined(separator: "_")
    }

    /// Saves the configuration, a new one under a new id. `false` when the server refused, with
    /// what it said in ``error``.
    func save() async -> Bool {
        guard !isReadOnly || blueprintConfig != nil, !isSaving else {
            return false
        }
        isSaving = true
        defer { isSaving = false }
        let savedId = id ?? newId()
        let submitted = config
        switch await server(.save(kind: kind, id: savedId, config: submitted.value)) {
        case .success:
            id = savedId
            var kept = submitted
            kept.migratedDeprecated = false
            saved = kept
            if config == submitted {
                config = kept
            }
            blueprintConfig = nil
            isReadOnly = false
            error = nil
            problems = []
            return true
        case let .failure(failure):
            error = failure.message ?? ""
            await validate()
            return false
        }
    }

    /// Removes it from the server. `false` when the server refused.
    func delete() async -> Bool {
        guard let id else {
            return false
        }
        switch await server(.delete(kind: kind, id: id)) {
        case .success:
            isDeleted = true
            return true
        case let .failure(failure):
            error = failure.message ?? ""
            return false
        }
    }

    /// Shows what the blueprint's configuration becomes with its inputs (`blueprint/substitute`),
    /// read-only until it is confirmed.
    func takeControl() async {
        guard let use = config.blueprint else {
            return
        }
        let request = AutomationsServerRequest.substituteBlueprint(
            domain: domain,
            path: use.path,
            input: .object(use.input)
        )
        switch await server(request) {
        case let .success(value):
            var substituted = AutomationEditorConfig(
                kind: kind,
                value: value["substituted_config"] ?? .object([:])
            )
            for key in ["id", "alias", "description"] {
                substituted.fields[key] = config.fields[key]
            }
            blueprintConfig = config
            config = substituted
            isReadOnly = true
        case let .failure(failure):
            error = failure.message ?? ""
        }
    }

    /// Goes back to the blueprint's configuration, the preview not kept.
    func cancelTakeControl() {
        guard let blueprintConfig else {
            return
        }
        config = blueprintConfig
        self.blueprintConfig = nil
        isReadOnly = false
    }

    /// Keeps the previewed configuration as the one being edited: it is saved when the user saves.
    func confirmTakeControl() {
        blueprintConfig = nil
        isReadOnly = false
    }

    /// Asks the server to do something the editor offers; what it said when it refused goes to
    /// ``error``.
    @discardableResult
    func perform(_ request: AutomationsServerRequest) async -> HADashboardValue? {
        switch await server(request) {
        case let .success(value):
            return value
        case let .failure(failure):
            error = failure.message ?? ""
            return nil
        }
    }
}
