import AppIntents
import Foundation
import Shared

/// Opens an entity's more-info dialog in the frontend, or the native camera player for a camera.
///
/// Spotlight runs this intent when someone taps one of the indexed entities, which is why it exists
/// separately from the widget control's `OpenEntityAppIntent`: only an `OpenIntent` with a `target`
/// parameter is picked up for that. `HomeAssistantAppShortcuts` offers it by voice too, so asking for
/// an entity lands on the same dialog as tapping its search result.
///
/// What is offered out loud is the same list a question about a state gets; what a Spotlight tap
/// hands over resolves through the entity's own query, which stays as wide as the index.
@available(macOS 13.0, *)
struct ShowEntityDetailsAppIntent: OpenIntent {
    static var title: LocalizedStringResource = .init(
        "app_intents.show_entity_details.title",
        defaultValue: "Show Entity Details"
    )

    // periphery:ignore - App Intents reads it when the app is built, no code does
    static let description = IntentDescription(.init(
        "app_intents.show_entity_details.description",
        defaultValue: "Opens a device or sensor in Home Assistant to show its details and controls, without changing it"
    ))

    @Parameter(
        title: .init("app_intents.show_entity_details.parameter.entity", defaultValue: "Entity"),
        description: .init(
            "app_intents.show_entity_details.parameter.entity.description",
            defaultValue: "The device or sensor to show, such as a light, a door, a thermostat or a camera"
        ),
        optionsProvider: ReadableEntityOptionsProvider()
    )
    var target: HAAppEntityAppIntentEntity

    func perform() async throws -> some IntentResult {
        guard let url = AppConstants.openEntityOrCameraDestinationURL(
            entityId: target.entityId,
            serverId: target.serverId
        ) else {
            return .result()
        }
        await MainActor.run {
            URLOpener.shared.open(url, options: [:], completionHandler: nil)
        }
        return .result()
    }
}

#if canImport(AppIntents, _version: 301.2.12) && !os(watchOS)
@available(iOS 27.3, macOS 27.3, *)
extension ShowEntityDetailsAppIntent: ToolIntent {}
#endif
