import Shared
import SwiftUI
import WidgetKit

struct WidgetOpenPageEntry: TimelineEntry {
    var date = Date()
    var pages: [PageAppEntity] = []
    /// True for the sample pages, which belong to no real server. WidgetKit draws them in the gallery,
    /// but also on the lock screen in place of the configured page while widget data is hidden there.
    var isPreview = false

    /// The tiles for the pages. Sample ones carry no link: the placeholder is made without the widget's
    /// configuration, so it can't name the user's page. The app reads the configuration from the tap
    /// instead, see `WidgetOpenPageAppIntent.launchURL`.
    var tiles: [WidgetBasicViewModel] {
        let showSubtitle = !isPreview && Current.servers.all.count > 1

        return pages.map { page in
            WidgetBasicViewModel(
                id: page.id,
                title: page.panel.title,
                subtitle: showSubtitle ? server(for: page)?.info.name : nil,
                interactionType: isPreview ? .opensApp : .widgetURL(widgetURL(for: page)),
                icon: MaterialDesignIcons(
                    serversideValueNamed: page.panel.icon ?? "",
                    fallback: .cogOutlineIcon
                ),
                iconColor: Color(AppConstants.darkerTintColor)
            )
        }
    }

    private func server(for page: PageAppEntity) -> Server? {
        Current.servers.all.first { $0.identifier.rawValue == page.serverId } ?? Current.servers.all.first
    }

    private func widgetURL(for page: PageAppEntity) -> URL {
        page.widgetURL(serverId: server(for: page)?.identifier.rawValue ?? "") ?? AppConstants.deeplinkURL
    }
}
