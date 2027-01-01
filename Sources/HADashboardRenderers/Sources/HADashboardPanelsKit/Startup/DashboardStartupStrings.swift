import Foundation
import HADashboardUIKit

/// The words about a server's startup: its details (`dialog-startup-progress`) and what is said in
/// passing while it starts and once it has, in English unless the host hands translations in
/// through ``DashboardPanelStrings/startup``. A value with arguments is a function of them.
///
/// The English is the frontend's (`src/translations/en.json`), key by key.
public struct DashboardStartupStrings {
    // MARK: The steps of a startup (`ui.startup_progress.phase.*`)

    /// `ui.startup_progress.phase.preparing`
    public var phasePreparing = "Preparing startup"
    /// `ui.startup_progress.phase.setup`
    public var phaseSetup = "Setting up integrations"
    /// `ui.startup_progress.phase.wrap_up`
    public var phaseWrapUp = "Finishing integration setup"
    /// `ui.startup_progress.phase.starting`
    public var phaseStarting = "Running final startup tasks"
    /// `ui.startup_progress.phase.running`
    public var phaseRunning = "Home Assistant has started"

    // MARK: The details (`ui.startup_progress.*`)

    /// `ui.startup_progress.details`: the details' title, and what opens them from the notice
    /// that the server is starting.
    public var details = "Startup details"
    /// `ui.startup_progress.integrations`: "{done} of {total} integrations set up"
    public var integrations: (_ done: Int, _ total: Int) -> String = { "\($0) of \($1) integrations set up" }
    /// `ui.startup_progress.integrations_unknown`
    public var integrationsUnknown = "Not everything is available until startup is finished"
    /// `ui.startup_progress.elapsed`: "Starting for {seconds} s"
    public var elapsed: (_ seconds: Int) -> String = { "Starting for \($0) s" }
    /// `ui.startup_progress.active`
    public var active = "Setting up now"
    /// `ui.startup_progress.seconds`: "{seconds} s", the seconds already written out.
    public var seconds: (_ seconds: String) -> String = { "\($0) s" }
    /// `ui.startup_progress.failed`
    public var failed = "Failed to set up"
    /// `ui.startup_progress.started`: "Home Assistant started in {seconds} s."
    public var started: (_ seconds: Int) -> String = { "Home Assistant started in \($0) s." }
    /// `ui.startup_progress.started_with_issues`: "Home Assistant started in {seconds} s. {count}
    /// integrations need attention."
    public var startedWithIssues: (_ seconds: Int, _ count: Int) -> String = { seconds, count in
        "Home Assistant started in \(seconds) s. "
            + (count == 1 ? "\(count) integration needs" : "\(count) integrations need") + " attention."
    }

    /// `ui.startup_progress.slowest`
    public var slowest = "Slowest integrations"
    /// `ui.startup_progress.open_integrations`
    public var openIntegrations = "Open integrations"

    // MARK: Said in passing (`ui.startup_progress.*`, `ui.notification_toast.*`)

    /// `ui.startup_progress.starting`: what is said while the server starts.
    public var starting = "Home Assistant is starting"
    /// `ui.startup_progress.starting_secondary`: under it.
    public var startingSecondary = "Some features may not be available yet"
    /// `ui.notification_toast.started`: what is said once the server has started.
    public var noticeStarted = "Home Assistant has started!"
    /// `ui.notification_toast.started_with_issues`: "Home Assistant has started. {count}
    /// integrations need attention."
    public var noticeStartedWithIssues: (_ count: Int) -> String = { count in
        "Home Assistant has started. "
            + (count == 1 ? "\(count) integration needs" : "\(count) integrations need") + " attention."
    }

    /// `ui.notification_toast.details`: what opens the details once the server has started.
    public var noticeDetails = "Details"

    public init() {}

    /// The step a startup is in, in words. One this version does not know is said to be starting.
    public func phase(_ phase: BootstrapPhase) -> String {
        switch phase {
        case .preparing: phasePreparing
        case .setup: phaseSetup
        case .wrapUp: phaseWrapUp
        case .starting: phaseStarting
        case .running: phaseRunning
        case .unknown: starting
        }
    }

    /// What a notice says, and under it when it says more.
    public func notice(_ notice: StartupNotice) -> (message: String, supporting: String?) {
        switch notice {
        case .starting: (starting, startingSecondary)
        case let .started(issues): (issues > 0 ? noticeStartedWithIssues(issues) : noticeStarted, nil)
        }
    }

    /// What opens the details from a notice.
    public func detailsAction(of notice: StartupNotice) -> String {
        switch notice {
        case .starting: details
        case .started: noticeDetails
        }
    }
}
