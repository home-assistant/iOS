import HADashboardPanelsKit
import Shared

extension DashboardStartupStrings {
    /// The words about the server's startup, in the app's languages.
    static var app: DashboardStartupStrings {
        var strings = DashboardStartupStrings()
        strings.phasePreparing = FrontendStrings.uiStartupProgressPhasePreparing
        strings.phaseSetup = FrontendStrings.uiStartupProgressPhaseSetup
        strings.phaseWrapUp = FrontendStrings.uiStartupProgressPhaseWrapUp
        strings.phaseStarting = FrontendStrings.uiStartupProgressPhaseStarting
        strings.phaseRunning = FrontendStrings.uiStartupProgressPhaseRunning
        strings.details = FrontendStrings.uiStartupProgressDetails
        strings.integrations = { FrontendStrings.format(
            FrontendStrings.uiStartupProgressIntegrations,
            ["done": $0, "total": $1]
        ) }
        strings.integrationsUnknown = FrontendStrings.uiStartupProgressIntegrationsUnknown
        strings.elapsed = { FrontendStrings.format(FrontendStrings.uiStartupProgressElapsed, ["seconds": $0]) }
        strings.active = FrontendStrings.uiStartupProgressActive
        strings.seconds = { FrontendStrings.format(FrontendStrings.uiStartupProgressSeconds, ["seconds": $0]) }
        strings.failed = FrontendStrings.uiStartupProgressFailed
        strings.started = { FrontendStrings.format(FrontendStrings.uiStartupProgressStarted, ["seconds": $0]) }
        strings.startedWithIssues = { seconds, count in
            FrontendStrings.format(
                FrontendStrings.uiStartupProgressStartedWithIssues,
                ["seconds": seconds, "count": count]
            )
        }
        strings.slowest = FrontendStrings.uiStartupProgressSlowest
        strings.openIntegrations = FrontendStrings.uiStartupProgressOpenIntegrations
        strings.starting = FrontendStrings.uiStartupProgressStarting
        strings.startingSecondary = FrontendStrings.uiStartupProgressStartingSecondary
        strings.noticeStarted = FrontendStrings.uiNotificationToastStarted
        strings.noticeStartedWithIssues = { count in
            FrontendStrings.format(FrontendStrings.uiNotificationToastStartedWithIssues, ["count": count])
        }
        strings.noticeDetails = FrontendStrings.uiNotificationToastDetails
        return strings
    }
}
