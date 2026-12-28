import Shared

/// What a kind of related item is called in the user's language.
enum DashboardRelatedKindText {
    static func text(for kind: RelatedItemKind) -> String {
        switch kind {
        case .entity: FrontendStrings.uiComponentsRelatedItemsEntity
        case .device: FrontendStrings.uiComponentsRelatedItemsDevice
        case .integration: FrontendStrings.uiComponentsRelatedItemsIntegration
        case .area: FrontendStrings.uiComponentsRelatedItemsArea
        case .group: FrontendStrings.uiComponentsRelatedItemsGroup
        case .scene: FrontendStrings.uiComponentsRelatedItemsScene
        case .automation: FrontendStrings.uiComponentsRelatedItemsAutomation
        case .script: FrontendStrings.uiComponentsRelatedItemsScript
        }
    }
}
