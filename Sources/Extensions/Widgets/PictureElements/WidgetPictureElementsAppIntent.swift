import AppIntents
import Foundation

@available(iOS 17.0, macOS 14.0, watchOS 10.0, *)
struct WidgetPictureElementsAppIntent: AppIntent, WidgetConfigurationIntent {
    static let title: LocalizedStringResource = .init(
        "widgets.picture_elements.title",
        defaultValue: "Picture elements"
    )
    static var isDiscoverable: Bool = false

    @Parameter(title: .init("widgets.picture_elements.parameter.card", defaultValue: "Card"))
    var card: WidgetPictureElementsCardAppEntity?

    // On unless turned off: a picture does not look like something that can be out of date.
    @Parameter(
        title: .init("widgets.custom.show_last_update_time.param.title", defaultValue: "Show last update time"),
        default: true
    )
    var showLastUpdateTime: Bool

    @Parameter(
        title: .init("widgets.picture_elements.parameter.background", defaultValue: "Background"),
        default: .picture
    )
    var background: WidgetPictureElementsBackground

    @Parameter(
        title: .init("widgets.picture_elements.parameter.rotation", defaultValue: "Rotation"),
        default: WidgetPictureElementsRotation.none
    )
    var rotation: WidgetPictureElementsRotation

    // For pictures whose icons are too close together to tap.
    @Parameter(
        title: .init("widgets.picture_elements.parameter.numbered_buttons", defaultValue: "Numbered buttons"),
        default: false
    )
    var showNumberedButtons: Bool

    static var parameterSummary: some ParameterSummary {
        Summary()
    }

    func perform() async throws -> some IntentResult {
        .result()
    }
}
