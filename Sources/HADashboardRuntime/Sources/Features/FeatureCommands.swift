import HAKit

/// The buttons of the features that are a row of commands: the frontend's
/// `hui-vacuum-commands-card-feature`, `hui-lawn-mower-commands-card-feature` and
/// `hui-counter-actions-card-feature`.
///
/// A command the entity has no feature for is left out; one that does not apply in the state the
/// entity is in is disabled, as is every button of an entity that is unavailable.
public enum FeatureCommands {
    /// The vacuum's commands the feature names, or start/pause, stop and return home.
    public static func vacuum(_ entity: HAEntity, commands: [String]?, strings: DashboardStrings)
        -> [FeatureCommandButton] {
        let rules = VacuumRules(state: entity.state, features: DashboardEntityAttributes(entity).supportedFeatures)
        let wanted = commands ?? ["start_pause", "stop", "return_home"]
        return wanted.compactMap { command -> FeatureCommandButton? in
            func button(_ icon: MaterialDesignIcons, _ label: String, _ service: Service, disabled: Bool = false)
                -> FeatureCommandButton {
                FeatureCommandButton(
                    id: command, icon: icon, label: label, service: service,
                    isDisabled: disabled || rules.isUnavailable
                )
            }
            switch command {
            case "start_pause" where rules.supports(.pause) || rules.supports(.start):
                if !rules.supports(.state), !rules.supports(.start), rules.supports(.pause) {
                    return button(.playPauseIcon, strings.vacuumStartPause, .startPause)
                }
                return rules.isCleaning && rules.supports(.pause)
                    ? button(.pauseIcon, strings.vacuumPause, .pause)
                    : button(.playIcon, strings.vacuumStart, .start, disabled: rules.isCleaning)
            case "stop" where rules.supports(.stop):
                return button(.stopIcon, strings.vacuumStop, .stop, disabled: !rules.canStop)
            case "clean_spot" where rules.supports(.cleanSpot):
                return button(.targetVariantIcon, strings.vacuumCleanSpot, .cleanSpot)
            case "locate" where rules.supports(.locate):
                return button(.mapMarkerIcon, strings.vacuumLocate, .locate)
            case "return_home" where rules.supports(.returnHome):
                return button(
                    .homeImportOutlineIcon,
                    strings.vacuumReturnHome,
                    .returnToBase,
                    disabled: !rules.canReturnHome
                )
            default:
                return nil
            }
        }
    }

    /// The mower's commands the feature names, or start/pause and dock.
    public static func lawnMower(_ entity: HAEntity, commands: [String]?, strings: DashboardStrings)
        -> [FeatureCommandButton] {
        let features = DashboardEntityAttributes(entity).supportedFeatures
        let isUnavailable = entity.state == Domain.State.unavailable.rawValue
        let wanted = commands ?? ["start_pause", "dock"]
        return wanted.compactMap { command -> FeatureCommandButton? in
            switch command {
            case "start_pause"
                where LawnMowerFeature.pause.isSupported(by: features)
                || LawnMowerFeature.startMowing.isSupported(by: features):
                let canPause = entity.state == "mowing" && LawnMowerFeature.pause.isSupported(by: features)
                return canPause
                    ? FeatureCommandButton(
                        id: command, icon: .pauseIcon, label: strings.lawnMowerPause, service: .pause,
                        isDisabled: isUnavailable
                    )
                    : FeatureCommandButton(
                        id: command, icon: .playIcon, label: strings.lawnMowerStart, service: .startMowing,
                        isDisabled: isUnavailable
                    )
            case "dock" where LawnMowerFeature.dock.isSupported(by: features):
                return FeatureCommandButton(
                    id: command, icon: .homeImportOutlineIcon, label: strings.lawnMowerDock, service: .dock,
                    isDisabled: isUnavailable || entity.state == "docked"
                )
            default:
                return nil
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
        return (actions ?? ["decrement", "reset", "increment"]).compactMap { action -> FeatureCommandButton? in
            switch action {
            case "decrement":
                return FeatureCommandButton(
                    id: action, icon: .minusIcon, label: strings.counterDecrement, service: .decrement,
                    isDisabled: isUnavailable || (value != nil && value == attributes.number("minimum"))
                )
            case "reset":
                return FeatureCommandButton(
                    id: action, icon: .restoreIcon, label: strings.counterReset, service: .reset,
                    isDisabled: isUnavailable
                )
            case "increment":
                return FeatureCommandButton(
                    id: action, icon: .plusIcon, label: strings.counterIncrement, service: .increment,
                    isDisabled: isUnavailable || (value != nil && value == attributes.number("maximum"))
                )
            default:
                return nil
            }
        }
    }
}
