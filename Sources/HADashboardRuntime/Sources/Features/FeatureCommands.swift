import HAKit

/// The buttons of the features that are a row of commands: the frontend's
/// `hui-vacuum-commands-card-feature`, `hui-lawn-mower-commands-card-feature` and
/// `hui-counter-actions-card-feature`.
///
/// A command the entity has no feature for is left out, as is a name the app does not know; one
/// that does not apply in the state the entity is in is disabled, as is every button of an entity
/// that is unavailable.
public enum FeatureCommands {
    /// The vacuum's commands the feature names, or start/pause, stop and return home.
    public static func vacuum(_ entity: HAEntity, commands: [String]?, strings: DashboardStrings)
        -> [FeatureCommandButton] {
        let rules = VacuumRules(state: entity.state, features: DashboardEntityAttributes(entity).supportedFeatures)
        let wanted = commands.map { $0.compactMap(VacuumCommand.init(rawValue:)) } ?? VacuumCommand.defaults
        return wanted
            .filter { $0.features.contains(where: rules.supports) }
            .map { command in
                func button(_ icon: MaterialDesignIcons, _ label: String, _ service: Service, disabled: Bool = false)
                    -> FeatureCommandButton {
                    FeatureCommandButton(
                        id: command.rawValue, icon: icon, label: label, service: service,
                        isDisabled: disabled || rules.isUnavailable
                    )
                }
                switch command {
                case .startPause:
                    if !rules.supports(.state), !rules.supports(.start), rules.supports(.pause) {
                        return button(.playPauseIcon, strings.vacuumStartPause, .startPause)
                    }
                    return rules.isCleaning && rules.supports(.pause)
                        ? button(.pauseIcon, strings.vacuumPause, .pause)
                        : button(.playIcon, strings.vacuumStart, .start, disabled: rules.isCleaning)
                case .stop:
                    return button(.stopIcon, strings.vacuumStop, .stop, disabled: !rules.canStop)
                case .cleanSpot:
                    return button(.targetVariantIcon, strings.vacuumCleanSpot, .cleanSpot)
                case .locate:
                    return button(.mapMarkerIcon, strings.vacuumLocate, .locate)
                case .returnHome:
                    return button(
                        .homeImportOutlineIcon,
                        strings.vacuumReturnHome,
                        .returnToBase,
                        disabled: !rules.canReturnHome
                    )
                }
            }
    }

    /// The mower's commands the feature names, or start/pause and dock.
    public static func lawnMower(_ entity: HAEntity, commands: [String]?, strings: DashboardStrings)
        -> [FeatureCommandButton] {
        let features = DashboardEntityAttributes(entity).supportedFeatures
        let state = LawnMowerState(rawValue: entity.state)
        let isUnavailable = state == .unavailable
        let wanted = commands.map { $0.compactMap(LawnMowerCommand.init(rawValue:)) } ?? LawnMowerCommand.allCases
        return wanted
            .filter { command in command.features.contains { $0.isSupported(by: features) } }
            .map { command in
                switch command {
                case .startPause:
                    let canPause = state == .mowing && LawnMowerFeature.pause.isSupported(by: features)
                    return canPause
                        ? FeatureCommandButton(
                            id: command.rawValue, icon: .pauseIcon, label: strings.lawnMowerPause, service: .pause,
                            isDisabled: isUnavailable
                        )
                        : FeatureCommandButton(
                            id: command.rawValue, icon: .playIcon, label: strings.lawnMowerStart,
                            service: .startMowing, isDisabled: isUnavailable
                        )
                case .dock:
                    return FeatureCommandButton(
                        id: command.rawValue, icon: .homeImportOutlineIcon, label: strings.lawnMowerDock,
                        service: .dock, isDisabled: isUnavailable || state == .docked
                    )
                }
            }
    }

    /// The counter's actions the feature names, or decrement, reset and increment. A counter at
    /// its bound cannot go past it.
    public static func counter(_ entity: HAEntity, actions: [String]?, strings: DashboardStrings)
        -> [FeatureCommandButton] {
        let attributes = DashboardEntityAttributes(entity)
        let value = Int(entity.state).map(Double.init)
        let isUnavailable = entity.state == Domain.State.unavailable.rawValue
        let wanted = actions.map { $0.compactMap(CounterAction.init(rawValue:)) } ?? CounterAction.allCases
        return wanted.map { action in
            switch action {
            case .decrement:
                return FeatureCommandButton(
                    id: action.rawValue, icon: .minusIcon, label: strings.counterDecrement, service: .decrement,
                    isDisabled: isUnavailable || (value != nil && value == attributes.number("minimum"))
                )
            case .reset:
                return FeatureCommandButton(
                    id: action.rawValue, icon: .restoreIcon, label: strings.counterReset, service: .reset,
                    isDisabled: isUnavailable
                )
            case .increment:
                return FeatureCommandButton(
                    id: action.rawValue, icon: .plusIcon, label: strings.counterIncrement, service: .increment,
                    isDisabled: isUnavailable || (value != nil && value == attributes.number("maximum"))
                )
            }
        }
    }
}
