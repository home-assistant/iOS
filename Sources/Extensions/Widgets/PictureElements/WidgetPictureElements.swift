import AppIntents
import Shared
import SwiftUI
import WidgetKit

@available(iOS 17, *)
struct WidgetPictureElements: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: WidgetsKind.pictureElements.rawValue,
            intent: WidgetPictureElementsAppIntent.self,
            provider: WidgetPictureElementsTimelineProvider()
        ) { entry in
            WidgetPictureElementsView(entry: entry)
        }
        .contentMarginsDisabledIfAvailable()
        .configurationDisplayName(L10n.Widgets.PictureElements.title)
        .description(L10n.Widgets.PictureElements.description)
        .supportedFamilies(WidgetPictureElementsSupportedFamilies.families)
        .disfavoredInCarPlayIfAvailable(for: WidgetPictureElementsSupportedFamilies.families)
    }
}

@available(iOS 18, *)
#Preview("Medium", as: .systemMedium) {
    WidgetPictureElements()
} timeline: {
    WidgetPictureElementsSample.entry(size: CGSize(width: 364, height: 170))
}

@available(iOS 27, *)
#Preview("Extra large portrait", as: .systemExtraLargePortrait) {
    WidgetPictureElements()
} timeline: {
    WidgetPictureElementsSample.entry(size: CGSize(width: 342, height: 554))
}
