import Foundation

/// What a card is, with the configuration of its type.
///
/// The cases are the card types that have a model. Anything else, a custom card included, is
/// `unknown` and keeps its place in the dashboard with its type and raw configuration
/// (``LovelaceCard/type``, ``LovelaceCard/raw``), for whoever reads the model to decide what to
/// do with it.
public enum LovelaceCardContent: Equatable, Sendable {
    case heading(LovelaceHeadingCard)
    case tile(LovelaceTileCard)
    case area(LovelaceAreaCard)
    case homeSummary(LovelaceHomeSummaryCard)
    case shortcut(LovelaceShortcutCard)
    case repairs(LovelaceSystemSummaryCard)
    case updates(LovelaceSystemSummaryCard)
    case discoveredDevices(LovelaceSystemSummaryCard)
    case markdown(LovelaceMarkdownCard)
    case emptyState(LovelaceEmptyStateCard)
    indirect case conditional(LovelaceConditionalCard)
    case pictureEntity(LovelacePictureEntityCard)
    case mediaControl(LovelaceMediaControlCard)
    case entities(LovelaceEntitiesCard)
    case verticalStack(LovelaceStackCard)
    case horizontalStack(LovelaceStackCard)
    case grid(LovelaceStackCard)
    /// Shown instead of the dashboard while Home Assistant is still starting.
    case button(LovelaceButtonCard)
    case entity(LovelaceEntityCard)
    case glance(LovelaceGlanceCard)
    case gauge(LovelaceGaugeCard)
    case light(LovelaceLightCard)
    case thermostat(LovelaceThermostatCard)
    case sensor(LovelaceSensorCard)
    case weatherForecast(LovelaceWeatherForecastCard)
    case clock(LovelaceClockCard)
    case picture(LovelacePictureCard)
    case toggleGroup(LovelaceToggleGroupCard)
    case alert(LovelaceAlertCard)
    case logbook(LovelaceLogbookCard)
    case starting
    /// Shown instead of the dashboard while Home Assistant is in recovery mode.
    case recoveryMode
    /// A card type with no model, or one whose configuration is missing what the card cannot do
    /// without (a tile with no entity).
    case unknown

    init(type: String, value: LovelaceValue) {
        let content: LovelaceCardContent? = switch type {
        case "heading": .heading(LovelaceHeadingCard(value: value))
        case "tile": LovelaceTileCard(value: value).map(LovelaceCardContent.tile)
        case "area": LovelaceAreaCard(value: value).map(LovelaceCardContent.area)
        case "home-summary": .homeSummary(LovelaceHomeSummaryCard(value: value))
        case "shortcut": .shortcut(LovelaceShortcutCard(value: value))
        case "repairs": .repairs(LovelaceSystemSummaryCard(value: value))
        case "updates": .updates(LovelaceSystemSummaryCard(value: value))
        case "discovered-devices": .discoveredDevices(LovelaceSystemSummaryCard(value: value))
        case "markdown": .markdown(LovelaceMarkdownCard(value: value))
        case "empty-state": .emptyState(LovelaceEmptyStateCard(value: value))
        case "conditional": LovelaceConditionalCard(value: value).map(LovelaceCardContent.conditional)
        case "picture-entity": LovelacePictureEntityCard(value: value).map(LovelaceCardContent.pictureEntity)
        case "media-control": LovelaceMediaControlCard(value: value).map(LovelaceCardContent.mediaControl)
        case "entities": .entities(LovelaceEntitiesCard(value: value))
        case "vertical-stack": .verticalStack(LovelaceStackCard(value: value))
        case "horizontal-stack": .horizontalStack(LovelaceStackCard(value: value))
        case "grid": .grid(LovelaceStackCard(value: value))
        case "button": .button(LovelaceButtonCard(value: value))
        case "entity": LovelaceEntityCard(value: value).map(LovelaceCardContent.entity)
        case "glance": .glance(LovelaceGlanceCard(value: value))
        case "gauge": LovelaceGaugeCard(value: value).map(LovelaceCardContent.gauge)
        case "light": LovelaceLightCard(value: value).map(LovelaceCardContent.light)
        case "thermostat": LovelaceThermostatCard(value: value).map(LovelaceCardContent.thermostat)
        case "sensor": LovelaceSensorCard(value: value).map(LovelaceCardContent.sensor)
        case "weather-forecast": LovelaceWeatherForecastCard(value: value).map(LovelaceCardContent.weatherForecast)
        case "clock": .clock(LovelaceClockCard(value: value))
        case "picture": .picture(LovelacePictureCard(value: value))
        case "toggle-group": .toggleGroup(LovelaceToggleGroupCard(value: value))
        case "alert": LovelaceAlertCard(value: value).map(LovelaceCardContent.alert)
        case "logbook": .logbook(LovelaceLogbookCard(value: value))
        case "starting": .starting
        case "recovery-mode": .recoveryMode
        default: nil
        }
        self = content ?? .unknown
    }
}
