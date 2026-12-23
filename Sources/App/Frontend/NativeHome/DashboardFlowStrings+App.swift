import HADashboardPanelsKit
import Shared

extension DashboardFlowStrings {
    /// The words of the pages that run data entry flows, in the user's language.
    static var app: DashboardFlowStrings {
        var strings = DashboardFlowStrings()
        strings.submit = L10n.NativeHome.Flow.submit
        strings.next = L10n.NativeHome.Flow.next
        strings.close = L10n.closeLabel
        strings.finish = L10n.NativeHome.Flow.finish
        strings.cancel = L10n.cancelLabel
        strings.error = L10n.NativeHome.Flow.error
        strings.failed = L10n.NativeHome.Flow.failed
        strings.openWebsite = L10n.NativeHome.Flow.openWebsite
        strings.externalDescription = L10n.NativeHome.Flow.externalDescription
        strings.success = L10n.NativeHome.Flow.success
        // A format the page fills in with what was made.
        strings.createdConfig = L10n.NativeHome.Flow.createdConfig("%@")
        strings.optionsSaved = L10n.NativeHome.Flow.optionsSaved
        strings.repaired = L10n.NativeHome.Flow.repaired
        strings.aborted = L10n.NativeHome.Flow.aborted
        strings.optionsTitle = L10n.NativeHome.Flow.optionsTitle
        strings.repairTitle = L10n.NativeHome.Flow.repairTitle
        strings.inProgress = L10n.NativeHome.Flow.inProgress
        strings.requiredFieldsMissing = L10n.NativeHome.Flow.requiredFieldsMissing
        strings.previewUnavailable = L10n.NativeHome.Flow.previewUnavailable
        strings.addIntegration = L10n.NativeHome.Flow.addIntegration
        strings.searchIntegrations = L10n.NativeHome.Flow.searchIntegrations
        strings.yamlOnly = { L10n.NativeHome.Flow.yamlOnly($0) }
        strings.supportedBy = { L10n.NativeHome.Flow.supportedBy($0, $1) }
        strings.createHelper = L10n.NativeHome.Flow.createHelper
        strings.configure = L10n.NativeHome.Flow.configure
        strings.custom = L10n.NativeHome.Flow.custom
        strings.noResults = L10n.NativeHome.Flow.noResults
        return strings
    }
}
