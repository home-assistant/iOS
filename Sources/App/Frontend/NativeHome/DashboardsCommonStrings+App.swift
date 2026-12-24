import HADashboardPanelsKit
import Shared

extension DashboardsCommonStrings {
    /// The words the dashboards' pages share in the user's language, from the app's translations.
    static var app: DashboardsCommonStrings {
        var strings = DashboardsCommonStrings()
        strings.ok = L10n.NativeHome.Dashboards.Common.ok
        strings.cancel = L10n.NativeHome.Dashboards.Common.cancel
        strings.delete = L10n.NativeHome.Dashboards.Common.delete
        strings.save = L10n.NativeHome.Dashboards.Common.save
        strings.reset = L10n.NativeHome.Dashboards.Common.reset
        strings.menu = L10n.NativeHome.Dashboards.Common.menu
        strings.close = L10n.NativeHome.Dashboards.Common.close
        strings.add = L10n.NativeHome.Dashboards.Common.add
        strings.edit = L10n.NativeHome.Dashboards.Common.edit
        strings.next = L10n.NativeHome.Dashboards.Common.next
        strings.back = L10n.NativeHome.Dashboards.Common.back
        strings.remove = L10n.NativeHome.Dashboards.Common.remove
        strings.unknownError = L10n.NativeHome.Dashboards.Common.unknownError
        strings.failedToLoad = L10n.NativeHome.Dashboards.Common.failedToLoad
        return strings
    }
}
