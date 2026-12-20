import HAKit

public extension FeatureCommands {
    /// The timer's actions the feature names, or start, pause and cancel: the frontend's
    /// `hui-timer-actions-card-feature`.
    ///
    /// `timer.start` starts an idle timer, resumes a paused one and restarts a running one with
    /// the duration it is set to, so its button says which it will do.
    static func timer(_ entity: HAEntity, actions: [String]?, strings: DashboardStrings) -> [FeatureCommandButton] {
        let state = entity.state
        let isUnavailable = state == Domain.State.unavailable.rawValue
        let isActive = state == EntityActivityState.active.rawValue
        let isIdle = state == EntityActivityState.idle.rawValue
        let wanted = actions.map { $0.compactMap(TimerAction.init(rawValue:)) } ?? TimerAction.defaults
        return wanted.map { action in
            func button(_ icon: MaterialDesignIcons, _ label: String, _ service: Service, disabled: Bool = false)
                -> FeatureCommandButton {
                FeatureCommandButton(
                    id: action.rawValue, icon: icon, label: label, service: service,
                    isDisabled: disabled || isUnavailable
                )
            }
            switch action {
            case .start:
                return isActive
                    ? button(.restartIcon, strings.timerRestart, .start)
                    : button(.playIcon, strings.timerStart, .start)
            case .pause:
                return button(.pauseIcon, strings.timerPause, .pause, disabled: !isActive)
            case .cancel:
                return button(.stopIcon, strings.timerCancel, .cancel, disabled: isIdle)
            case .finish:
                return button(.flagCheckeredIcon, strings.timerFinish, .finish, disabled: isIdle)
            }
        }
    }
}
