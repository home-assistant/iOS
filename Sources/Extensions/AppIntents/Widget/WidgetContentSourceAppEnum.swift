import AppIntents
import Foundation

@available(iOS 17.0, macOS 14.0, watchOS 10.0, *)
enum WidgetContentSourceAppEnum: String, Codable, Sendable, AppEnum {
    /// The widget picks a single entity and its value is generated automatically from the entity's state.
    case entity

    #if !os(macOS)
    /// The widget mirrors one of the watch complications the user already built, rendered by the very
    /// same views the watch and the complication editor use. A Mac has no watch complications to mirror.
    case complication
    #endif

    /// The user provides Jinja templates rendered by the server (requires an admin user).
    case template

    static let typeDisplayRepresentation = TypeDisplayRepresentation(
        name: .init("widgets.content_source.title", defaultValue: "Source")
    )
    #if os(macOS)
    static var caseDisplayRepresentations: [WidgetContentSourceAppEnum: DisplayRepresentation] = [
        .entity: DisplayRepresentation(title: .init("widgets.content_source.entity", defaultValue: "Entity")),
        .template: DisplayRepresentation(title: .init("widgets.content_source.template", defaultValue: "Template")),
    ]
    #else
    static var caseDisplayRepresentations: [WidgetContentSourceAppEnum: DisplayRepresentation] = [
        .entity: DisplayRepresentation(title: .init("widgets.content_source.entity", defaultValue: "Entity")),
        .complication: DisplayRepresentation(title: .init(
            "widgets.content_source.complication",
            defaultValue: "Complication"
        )),
        .template: DisplayRepresentation(title: .init("widgets.content_source.template", defaultValue: "Template")),
    ]
    #endif

    /// The server whose scripts the Details and Gauge widgets offer: with the template source, the
    /// configuration's server (the default one until another is picked); with the other sources,
    /// which pick no server, none, so every server's scripts are offered. An unset source is the
    /// default one, the entity source.
    static func scriptsServerId(source: Self?, selectedServerId: String?) -> String? {
        guard source == .template else { return nil }
        return IntentServerAppEntity.pickerServerId(selected: selectedServerId)
    }
}
