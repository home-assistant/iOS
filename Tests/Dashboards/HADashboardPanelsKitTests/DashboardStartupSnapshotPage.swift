import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI

/// The startup details at each of the moments the snapshot tests draw them, on the fixture host, in
/// a stack as a sheet shows them.
enum DashboardStartupSnapshotPage: String, CaseIterable {
    /// Before the server's first word.
    case waiting
    /// The integrations being set up: the bar shows their share.
    case setup
    /// The slow ones waited for, one having failed: the bar only says work goes on.
    case wrapUp = "wrap-up"
    /// Started, everything set up.
    case finished
    /// Started, with integrations that failed.
    case finishedWithFailures = "finished-with-failures"
    /// A server that says nothing of its startup, shown by its core's state.
    case withoutProgress = "without-progress"

    /// What the fixture server says of its startup; `nil` when it says nothing at all.
    private var messages: [HADashboardValue]? {
        switch self {
        case .waiting: []
        case .setup: [DashboardStartupPreviewFixtures.preparing, DashboardStartupPreviewFixtures.settingUp]
        case .wrapUp: [DashboardStartupPreviewFixtures.wrappingUp]
        case .finished: [DashboardStartupPreviewFixtures.started]
        case .finishedWithFailures: [DashboardStartupPreviewFixtures.startedWithFailures]
        case .withoutProgress: nil
        }
    }

    private var coreState: ServerCoreState {
        switch self {
        case .waiting, .setup, .wrapUp: .notRunning
        case .withoutProgress: .starting
        case .finished, .finishedWithFailures: .running
        }
    }

    /// Taller than a phone where the integrations are many, so the whole of the list is drawn.
    var size: CGSize {
        self == .finished || self == .finishedWithFailures
            ? CGSize(width: 402, height: 1200)
            : PanelSnapshotRenderer.phone
    }

    @MainActor
    func view() -> some View {
        let host = DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context)
        host.coreState = coreState
        host.bootstrapProgressMessages = messages
        return NavigationStack {
            DashboardStartupProgressPage(host: host)
        }
        .environmentObject(host.context)
        // The bar that sweeps is held midway, to be drawn in the same place each time.
        .environment(\.haProgressBarFixedPhase, 0.375)
    }
}
