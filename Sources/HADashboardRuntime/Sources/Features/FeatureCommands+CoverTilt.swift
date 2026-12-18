import HAKit

public extension FeatureCommands {
    /// The buttons of a `cover-tilt` feature: open, stop and close the slats, each the cover
    /// supports, by `CoverAction`. A cover that can neither open nor close its slats gets none.
    /// The frontend's `hui-cover-tilt-card-feature`.
    static func coverTilt(_ entity: HAEntity, strings: DashboardStrings) -> [FeatureCommandButton] {
        let cover = CoverRules(state: entity.state, attributes: entity.attributes.dictionary)
        guard entity.domain == Domain.cover.rawValue, cover.supports(.openTilt) || cover.supports(.closeTilt) else {
            return []
        }
        return [CoverAction.open, .stop, .close]
            .filter { cover.supports(CoverRules.feature(for: $0, mode: .tilt)) }
            .map { action in
                let (icon, label): (MaterialDesignIcons, String) = switch action {
                case .open: (.arrowTopRightIcon, strings.coverOpenTiltLabel)
                case .stop: (.stopIcon, strings.coverStopLabel)
                case .close: (.arrowBottomLeftIcon, strings.coverCloseTiltLabel)
                }
                return FeatureCommandButton(
                    id: action.rawValue,
                    icon: icon,
                    label: label,
                    service: CoverRules.service(for: action, mode: .tilt),
                    isDisabled: !cover.canPerform(action, mode: .tilt)
                )
            }
    }
}
