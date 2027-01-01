import Foundation

/// What an automation or script editor opens on.
public enum DashboardEditorSource: Equatable {
    /// One the server keeps in its file, by its id (a script's object id): it can be changed.
    case stored(id: String)
    /// A new one, with what it starts from and the element whose list it opens on.
    case new(initial: HADashboardValue?, add: AutomationsAddElement?)
    /// One written elsewhere, by its entity: shown, and migrated at most.
    case readOnly(entityId: String)

    /// What the native editor opens on for one of the automation pages the frontend's editor
    /// can be on: a trace's is the automation it is of.
    init?(automation route: AutomationsRoute) {
        switch route {
        case let .automationEditor(id?, _, _), let .automationTrace(id, _):
            self = .stored(id: id)
        case .automationEditor:
            self = .new(initial: nil, add: nil)
        case let .automationShow(entityId):
            self = .readOnly(entityId: entityId)
        case .scriptEditor, .scriptShow, .scriptTrace, .sceneEditor, .blueprints, .blueprintImport, .blueprintEditor:
            return nil
        }
    }
}
