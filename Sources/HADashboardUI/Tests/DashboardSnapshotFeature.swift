/// Each feature `DashboardCardFeaturesView` draws natively, under a tile of an entity it works
/// for, and one it does not, which is said in place.
enum DashboardSnapshotFeature: String, CaseIterable {
    case lightBrightness = "light-brightness"
    case coverOpenClose = "cover-open-close"
    case targetTemperature = "target-temperature"
    case fanSpeed = "fan-speed"
    case alarmModes = "alarm-modes"
    case lockCommands = "lock-commands"
    case toggle
    case trendGraph = "trend-graph"
    case mediaPlayerPlayback = "media-player-playback"
    case numericInput = "numeric-input"
    case vacuumCommands = "vacuum-commands"
    case lawnMowerCommands = "lawn-mower-commands"
    case counterActions = "counter-actions"
    case climateHvacModes = "climate-hvac-modes"
    case climatePresetModes = "climate-preset-modes"
    case fanPresetModes = "fan-preset-modes"
    case selectOptions = "select-options"
    // Covers, valves and actions
    case coverPosition = "cover-position"
    case coverTilt = "cover-tilt"
    case coverTiltPosition = "cover-tilt-position"
    case coverPositionFavorite = "cover-position-favorite"
    case coverTiltFavorite = "cover-tilt-favorite"
    case valveOpenClose = "valve-open-close"
    case valvePosition = "valve-position"
    case valvePositionFavorite = "valve-position-favorite"
    case lockOpenDoor = "lock-open-door"
    case button
    case updateActions = "update-actions"
    case dateSet = "date-set"
    case lightColorTemp = "light-color-temp"
    case lightColor = "light-color"
    case lightColorFavorites = "light-color-favorites"
    case mediaPlayerVolumeSlider = "media-player-volume-slider"
    case mediaPlayerVolumeButtons = "media-player-volume-buttons"
    case fanDirection = "fan-direction"
    case fanOscillate = "fan-oscillate"
    case targetHumidity = "target-humidity"
    case humidifierToggle = "humidifier-toggle"
    case timerActions = "timer-actions"
    case timerPresets = "timer-presets"
    case temperatureForecast = "temperature-forecast"
    case precipitationForecast = "precipitation-forecast"
    case areaControls = "area-controls"
    case barGauge = "bar-gauge"
    case unsupported = "custom-feature"

    var entityId: String {
        switch self {
        case .lightBrightness, .unsupported: "light.ceiling"
        case .coverOpenClose: "cover.blinds"
        case .targetTemperature: "climate.living_room"
        case .fanSpeed, .fanPresetModes: "fan.bedroom"
        case .alarmModes: "alarm_control_panel.home"
        case .lockCommands: "lock.front_door"
        case .toggle: "switch.coffee_machine"
        case .trendGraph: "sensor.living_room_temperature"
        case .mediaPlayerPlayback: "media_player.living_room"
        case .numericInput: "number.target_humidity"
        case .vacuumCommands: "vacuum.robot"
        case .lawnMowerCommands: "lawn_mower.garden"
        case .counterActions: "counter.visitors"
        case .climateHvacModes, .climatePresetModes: "climate.bedroom"
        case .selectOptions: "select.heating_mode"
        // Covers, valves and actions
        case .coverPosition, .coverTilt, .coverTiltPosition, .coverPositionFavorite, .coverTiltFavorite:
            "cover.office_blinds"
        case .valveOpenClose, .valvePosition, .valvePositionFavorite: "valve.garden"
        case .lockOpenDoor: "lock.back_door"
        case .button: "button.doorbell"
        case .updateActions: "update.core"
        case .dateSet: "date.trip"
        case .lightColorTemp: "light.reading"
        case .lightColor, .lightColorFavorites: "light.desk"
        case .mediaPlayerVolumeSlider, .mediaPlayerVolumeButtons: "media_player.bedroom"
        case .fanDirection, .fanOscillate: "fan.desk"
        case .targetHumidity, .humidifierToggle: "humidifier.bedroom"
        case .timerActions, .timerPresets: "timer.laundry"
        case .temperatureForecast, .precipitationForecast: "weather.forecast"
        // Drawn under an area card instead.
        case .areaControls: ""
        case .barGauge: "sensor.living_room_humidity"
        }
    }

    /// The feature's own options, under its type, as YAML.
    private var options: String {
        switch self {
        case .alarmModes: "\n    modes: [armed_home, armed_away]"
        case .vacuumCommands: "\n    commands: [start_pause, stop, return_home]"
        case .lawnMowerCommands: "\n    commands: [start_pause, dock]"
        case .counterActions: "\n    actions: [decrement, reset, increment]"
        // Quoted: YAML reads a bare `off` as false.
        case .climateHvacModes: "\n    hvac_modes: [\"off\", heat, cool, auto]"
        case .lightColor: "\n    controls: hue_saturation"
        case .mediaPlayerVolumeButtons: "\n    step: 10"
        case .timerActions: "\n    actions: [start, pause, cancel, finish]"
        case .precipitationForecast: "\n    precipitation_type: probability"
        case .barGauge: "\n    severity:\n      green: 0\n      yellow: 40\n      red: 70"
        case .mediaPlayerPlayback, .numericInput, .lightBrightness, .coverOpenClose, .targetTemperature, .fanSpeed,
             .lockCommands, .toggle, .trendGraph, .climatePresetModes, .fanPresetModes, .selectOptions,
             .lightColorTemp, .lightColorFavorites, .mediaPlayerVolumeSlider, .fanDirection, .fanOscillate,
             .targetHumidity, .humidifierToggle, .timerPresets, .temperatureForecast, .areaControls,
             .unsupported: ""
        // Covers, valves and actions
        case .button: "\n    action_name: Ring"
        case .updateActions: "\n    backup: ask"
        case .coverPosition, .coverTilt, .coverTiltPosition, .coverPositionFavorite, .coverTiltFavorite,
             .valveOpenClose, .valvePosition, .valvePositionFavorite, .lockOpenDoor, .dateSet: ""
        }
    }

    /// A tile of the entity with the feature under it, or for a feature of an area, the living
    /// room's card.
    var yaml: String {
        if self == .areaControls {
            return "type: area\narea: living_room\nfeatures:\n  - type: \(rawValue)"
        }
        return "type: tile\nentity: \(entityId)\nfeatures:\n  - type: \(rawValue)\(options)"
    }
}
