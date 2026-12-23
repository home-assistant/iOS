import HADashboardPanelsKit
@testable import HomeAssistant
import Testing

/// What the app's own pages say about their server over the tab bar: how its startup is going,
/// that it is out of reach where the experiment puts that there, or nothing.
struct NativeHomeStatusNoticeTests {
    @Test func aServerThatAnswersAndRunsHasNothingSaidOfIt() {
        for style in NativeHomeDisconnectedStyle.allCases {
            let notice = NativeHomeStatusNotice.current(
                startup: nil,
                connectionStatus: .connected,
                disconnectedStyle: style
            )
            #expect(notice == nil)
        }
    }

    @Test(arguments: NativeHomeDisconnectedStyle.allCases)
    func aServerStillStartingIsSaidSoWhereverBeingOutOfReachIsSaid(style: NativeHomeDisconnectedStyle) {
        for status in [NativeHomeConnectionStatus.connected, .connecting] {
            let notice = NativeHomeStatusNotice.current(
                startup: .starting,
                connectionStatus: status,
                disconnectedStyle: style
            )
            #expect(notice == .starting)
        }
    }

    @Test func aServerThatHasJustStartedIsSaidSoWithWhatFailed() {
        let notice = NativeHomeStatusNotice.current(
            startup: .started(issues: 2),
            connectionStatus: .connected,
            disconnectedStyle: .subtitle
        )
        #expect(notice == .started(issues: 2))
    }

    @Test func aServerOutOfReachIsSaidSoOverTheTabBarOnlyWhereTheExperimentPutsItThere() {
        for style in NativeHomeDisconnectedStyle.allCases {
            let notice = NativeHomeStatusNotice.current(
                startup: nil,
                connectionStatus: .disconnected,
                disconnectedStyle: style
            )
            #expect(notice == (style == .bottomAccessory ? .disconnected : nil))
        }
    }

    @Test func aServerOutOfReachHasNothingSaidOfItsStartup() {
        let elsewhere = NativeHomeStatusNotice.current(
            startup: .starting,
            connectionStatus: .disconnected,
            disconnectedStyle: .subtitle
        )
        #expect(elsewhere == nil)
        let overTheTabBar = NativeHomeStatusNotice.current(
            startup: .starting,
            connectionStatus: .disconnected,
            disconnectedStyle: .bottomAccessory
        )
        #expect(overTheTabBar == .disconnected)
    }

    // MARK: - How far a startup has come, in the bar's one line

    private let strings = DashboardStartupStrings()

    @available(iOS 26.0, *)
    @Test func aServerThatTellsNothingOfItsStartupOnlySaysSomeFeaturesMayBeMissing() {
        let progress = StartupProgressView(progress: nil, coreState: .notRunning)
        #expect(NativeHomeStartupAccessory.detail(of: progress, strings: strings) == strings.startingSecondary)
    }

    @available(iOS 26.0, *)
    @Test func whileIntegrationsAreSetUpTheirCountIsSaid() {
        let progress = StartupProgressView(
            progress: BootstrapProgress(phase: .setup, elapsed: 12, total: 141, done: 140, failed: [], active: [:]),
            coreState: .notRunning
        )
        #expect(NativeHomeStartupAccessory.detail(of: progress, strings: strings) == strings.integrations(140, 141))
    }

    @available(iOS 26.0, *)
    @Test func inTheOtherStepsTheStepIsNamed() {
        let wrappingUp = StartupProgressView(
            progress: BootstrapProgress(phase: .wrapUp, elapsed: 30, total: 141, done: 141, failed: [], active: [:]),
            coreState: .notRunning
        )
        #expect(NativeHomeStartupAccessory.detail(of: wrappingUp, strings: strings) == strings.phaseWrapUp)
        let preparing = StartupProgressView(
            progress: BootstrapProgress(phase: .preparing, elapsed: 1, total: nil, done: 0, failed: [], active: [:]),
            coreState: .notRunning
        )
        #expect(NativeHomeStartupAccessory.detail(of: preparing, strings: strings) == strings.phasePreparing)
    }
}
