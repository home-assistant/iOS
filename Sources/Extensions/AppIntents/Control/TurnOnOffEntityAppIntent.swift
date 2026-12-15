import AppIntents
import Foundation
import Shared

/// Switches an entity on or off.
///
/// One intent for both directions, the way opening and closing a cover is one: the service still
/// comes from the entity's domain, so this turns on a light and opens a cover.
@available(macOS 13.0, watchOS 9.4, *)
struct TurnOnOffEntityAppIntent: AppIntent {
    static let title: LocalizedStringResource = .init(
        "app_intents.turn_on_off.title",
        defaultValue: "Turn on, off or toggle"
    )

    static let description = IntentDescription(.init(
        "app_intents.turn_on_off.description",
        defaultValue: "Turns a light, switch or fan on or off, or opens and closes a cover"
    ))

    static var parameterSummary: some ParameterSummary {
        Summary("\(\.$action) \(\.$entity)")
    }

    /// Toggling is the default because it is the only direction that is right whatever state the
    /// entity is already in: an action dropped into a shortcut without the direction being set, or a
    /// command that never says which way, flips the entity rather than silently only ever switching it
    /// on. The App Shortcuts still fix the direction, since "turn off" has to mean off.
    @Parameter(
        title: .init("app_intents.turn_on_off.action.name", defaultValue: "Action"),
        description: .init(
            "app_intents.turn_on_off.action.description",
            defaultValue: "Whether to turn it on, turn it off, or switch it to the opposite of what it is now"
        ),
        default: .toggle
    )
    var action: TurnOnOffActionAppEnum

    @Parameter(
        title: .init("app_intents.controllable_entity.parameter.entity", defaultValue: "Entity"),
        description: .init(
            "app_intents.controllable_entity.parameter.entity.description",
            defaultValue: "The device to switch, such as a light, a switch or a fan"
        )
    )
    var entity: ControllableEntityAppEntity

    init() {}

    /// Used by the App Shortcuts, which need the direction fixed so the phrase can name the entity.
    init(action: TurnOnOffActionAppEnum) {
        self.action = action
    }

    // The card is app-only: the view and the entity it draws aren't built for the watch, where a
    // spoken answer is the whole interaction anyway.
    #if os(watchOS)
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let dialog = try await ControlEntityIntentRunner.perform(action.runnerAction, on: entity)
        return .result(dialog: .init(stringLiteral: dialog))
    }
    #else
    func perform() async throws -> some IntentResult & ProvidesDialog & ShowsSnippetView {
        let outcome = try await ControlEntityIntentRunner.performShowingResult(action.runnerAction, on: entity)
        return .result(dialog: .init(stringLiteral: outcome.dialog)) {
            if let state = outcome.state {
                ControlResultSnippetView(state: state)
            }
        }
    }
    #endif
}

#if canImport(AppIntents, _version: 301.2.12) && !os(watchOS)
@available(iOS 27.3, macOS 27.3, *)
extension TurnOnOffEntityAppIntent: ToolIntent {}
#endif
