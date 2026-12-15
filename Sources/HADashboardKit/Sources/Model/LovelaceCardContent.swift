import Foundation

/// What a card is, with the configuration of its type.
///
/// The cases are the cards the app draws natively. Anything else, a custom card included, is
/// `unsupported` and keeps its place in the dashboard so the renderer can say what is missing.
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
    case starting
    /// Shown instead of the dashboard while Home Assistant is in recovery mode.
    case recoveryMode
    /// A card type with no native rendering yet, or one whose configuration is missing what the
    /// card cannot do without (a tile with no entity).
    case unsupported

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
        case "starting": .starting
        case "recovery-mode": .recoveryMode
        default: nil
        }
        self = content ?? .unsupported
    }
}
