@testable import HomeAssistant
import WidgetKit

/// A timeline context a test can build. WidgetKit's own `TimelineProviderContext` has no public
/// initializer, so providers take any `WidgetTimelineContext` and tests hand them this one.
struct WidgetTestTimelineContext: WidgetTimelineContext {
    var family: WidgetFamily = .systemMedium
    var isPreview = false
}
