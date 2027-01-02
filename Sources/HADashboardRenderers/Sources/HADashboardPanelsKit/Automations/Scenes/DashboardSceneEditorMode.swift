import Foundation

/// How the scene editor shows a scene (`_mode` of `ha-scene-editor`).
enum DashboardSceneEditorMode: String, CaseIterable {
    /// What the scene holds, as it was saved: entities and devices can only be removed.
    case review
    /// The scene applied to the home: what its entities are changed to is what it will hold.
    case live
}
