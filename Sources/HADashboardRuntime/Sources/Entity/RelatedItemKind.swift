/// A kind of thing an entity can be related to, by the key the server lists it under
/// (`search/related`), in the order the frontend's `ha-related-items` shows them.
public enum RelatedItemKind: String, CaseIterable {
    case entity
    case device
    case integration
    case area
    case group
    case scene
    case automation
    case script

    /// What the kind's section is called, in English: the app gives the words in the user's
    /// language.
    public var title: String {
        switch self {
        case .entity: "Entities"
        case .device: "Device"
        case .integration: "Integration"
        case .area: "Area"
        case .group: "Groups"
        case .scene: "Scenes"
        case .automation: "Automations"
        case .script: "Scripts"
        }
    }

    /// Whether the items of this kind are entities, whose details can be opened.
    public var isEntity: Bool {
        switch self {
        case .entity, .group, .scene, .automation, .script: true
        case .device, .integration, .area: false
        }
    }

    /// The page of the frontend's settings for an item of this kind, for the kinds that have one.
    public func settingsPath(for id: String) -> String? {
        switch self {
        case .device: "/config/devices/device/\(id)"
        case .area: "/config/areas/area/\(id)"
        case .integration: "/config/integrations/integration/\(id)"
        case .entity, .group, .scene, .automation, .script: nil
        }
    }
}
