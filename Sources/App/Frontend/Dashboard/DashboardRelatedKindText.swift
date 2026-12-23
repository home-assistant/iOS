import HADashboardUIKit
import Shared

/// What a kind of related item is called in the user's language.
enum DashboardRelatedKindText {
    static func text(for kind: RelatedItemKind) -> String {
        switch kind {
        case .entity: L10n.NativeHome.MoreInfo.Related.entity
        case .device: L10n.NativeHome.MoreInfo.Related.device
        case .integration: L10n.NativeHome.MoreInfo.Related.integration
        case .area: L10n.NativeHome.MoreInfo.Related.area
        case .group: L10n.NativeHome.MoreInfo.Related.group
        case .scene: L10n.NativeHome.MoreInfo.Related.scene
        case .automation: L10n.NativeHome.MoreInfo.Related.automation
        case .script: L10n.NativeHome.MoreInfo.Related.script
        }
    }
}
