import HADashboardPanelsKit
import Shared
import SwiftUI

/// The dialog that removes a device from a Z-Wave network (`dialog-zwave_js-remove-node`), in a
/// sheet with a navigation stack of its own. For a device of the registry it first offers to
/// exclude it or, for one that no longer answers, to remove it by force; from the options it asks
/// before starting an exclusion. An exclusion puts the controller in exclusion mode for two
/// minutes over its subscription, with the device's own instructions when it has any; leaving the
/// sheet while it listens stops it. It ends on the node that was removed, or on what went wrong.
///
/// Removing a device cannot be taken back: each way in is a button that says so, as the
/// frontend's are.
struct ZWaveJSRemoveNodeSheet<Host: DashboardIntegrationsHost>: View {
    private enum Step {
        case loading
        case start
        case startRemoval
        case startExclusion
        case exclusion
        case remove
        case finished
        case failed
        case timeout
    }

    private enum Run: Equatable {
        case exclusion(Int)
        case removal(Int)
    }

    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    private let entryId: String
    private let deviceId: String?
    private let skipsConfirmation: Bool
    @State private var step = Step.loading
    @State private var run: Run?
    @State private var runs = 0
    @State private var removedNodeId: Int?
    @State private var instructions: String?
    @State private var error: String?

    /// How long the controller listens for a device to exclude, in seconds
    /// (`EXCLUSION_TIMEOUT_SECONDS`).
    private var exclusionTimeout: Int { 120 }

    /// - Parameters:
    ///   - deviceId: the device to remove, when the sheet is opened from one.
    ///   - skipsConfirmation: starts the exclusion at once: the controller is already excluding.
    init(host: Host, entryId: String, deviceId: String? = nil, skipsConfirmation: Bool = false) {
        self.host = host
        self.entryId = entryId
        self.deviceId = deviceId
        self.skipsConfirmation = skipsConfirmation
    }

    private var deviceName: String {
        deviceId.flatMap { host.context.hass.devices[$0]?.displayName } ?? ""
    }

    var body: some View {
        IntegrationPageScroll {
            switch step {
            case .loading:
                ProgressView()
                    .frame(maxWidth: .infinity, minHeight: 120)
            case .start:
                Text(FrontendStrings.uiPanelConfigZwaveJsRemoveNodeIntroduction)
                HAGroupedList {
                    HAListItemButton(headline: FrontendStrings.uiPanelConfigZwaveJsRemoveNodeMenuExcludeDevice) {
                        startExclusion()
                    }
                    HAListItemButton(headline: FrontendStrings.uiPanelConfigZwaveJsRemoveNodeMenuRemoveDevice) {
                        startRemoval()
                    }
                }
            case .startRemoval:
                Text(FrontendStrings.format(
                    FrontendStrings.uiPanelConfigZwaveJsRemoveNodeFailedNodeIntro,
                    ["name": deviceName]
                ))
            case .startExclusion:
                Text(FrontendStrings.uiPanelConfigZwaveJsRemoveNodeExclusionIntro)
            case .exclusion:
                HAProgressBar(label: FrontendStrings.uiPanelConfigZwaveJsRemoveNodeReadyToRemove)
                Text(FrontendStrings.uiPanelConfigZwaveJsRemoveNodeReadyToRemove)
                    .bold()
                Text(FrontendStrings.uiPanelConfigZwaveJsRemoveNodeTriggerDeviceExclusion)
                if let instructions, !instructions.isEmpty {
                    HAMarkdownText(instructions)
                } else {
                    Text(FrontendStrings.uiPanelConfigZwaveJsRemoveNodeFollowDeviceInstructions)
                }
            case .remove:
                HAProgressBar(label: FrontendStrings.uiPanelConfigZwaveJsRemoveNodeRemovingDevice)
                Text(FrontendStrings.uiPanelConfigZwaveJsRemoveNodeRemovingDevice)
            case .finished:
                HAAlertView(
                    FrontendStrings.format(
                        FrontendStrings.uiPanelConfigZwaveJsRemoveNodeExclusionFinished,
                        ["id": removedNodeId.map(String.init) ?? ""]
                    ),
                    alertType: .success
                )
            case .failed, .timeout:
                Text(FrontendStrings.uiPanelConfigZwaveJsRemoveNodeExclusionFailed)
                if let error {
                    HAAlertView(error, alertType: .error)
                }
            }
        }
        .dashboardBottomButtons {
            actions
        }
        .navigationTitle(
            deviceId != nil ? FrontendStrings.uiPanelConfigZwaveJsRemoveNodeTitle : FrontendStrings
                .uiPanelConfigZwaveJsCommonRemoveNode
        )
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                CloseButton()
            }
        }
        .interactiveDismissDisabled()
        .task {
            await begin()
        }
        .task(id: run) {
            await follow()
        }
        .onDisappear {
            // Leaving while the controller listens stops the exclusion, as the frontend's does.
            if step == .exclusion {
                Task {
                    _ = await host.integrations(.zwaveJS(.stopExclusion(entryId: entryId)))
                }
            }
        }
    }

    @ViewBuilder
    private var actions: some View {
        switch step {
        case .loading, .start:
            EmptyView()
        case .startRemoval:
            bar(FrontendStrings.uiCommonRemove, isDestructive: true) {
                startRemoval()
            }
        case .startExclusion:
            bar(FrontendStrings.uiPanelConfigZwaveJsRemoveNodeStartExclusion, isDestructive: true) {
                startExclusion()
            }
        case .exclusion:
            bar(FrontendStrings.uiPanelConfigZwaveJsRemoveNodeCancelExclusion, isDestructive: false) {
                dismiss()
            }
        case .remove, .finished, .failed, .timeout:
            EmptyView()
        }
    }

    private func bar(_ title: String, isDestructive: Bool, action: @escaping () -> Void) -> some View {
        Group {
            if isDestructive {
                Button(action: action) {
                    Text(title)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.negativeButton)
            } else {
                Button(action: action) {
                    Text(title)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.secondaryButton)
            }
        }
    }

    /// `_start`: a device that is dead is offered its removal by force; one that answers, the
    /// choice, with its exclusion instructions read meanwhile; without a device, the question, or
    /// the exclusion at once.
    private func begin() async {
        guard let deviceId else {
            if skipsConfirmation {
                startExclusion()
            } else {
                step = .startExclusion
            }
            return
        }
        var isDead = false
        if case let .success(value) = await host.integrations(.zwaveJS(.nodeStatus(deviceId: deviceId))) {
            isDead = ZWaveJSNodeStatus(value: value["status"]) == .dead
        }
        step = isDead ? .startRemoval : .start
        if !isDead, case let .success(value) = await host.integrations(.zwaveJS(.nodeMetadata(deviceId: deviceId))) {
            instructions = ZWaveJSNodeMetadata(value: value).exclusion?.trimmingCharacters(in: .whitespacesAndNewlines)
        }
    }

    private func startExclusion() {
        step = .exclusion
        runs += 1
        run = .exclusion(runs)
    }

    private func startRemoval() {
        step = .remove
        runs += 1
        run = .removal(runs)
    }

    /// Follows the exclusion or the removal over its subscription, an exclusion for two minutes
    /// at most.
    private func follow() async {
        guard let run else {
            return
        }
        let subscription: ZWaveJSServerSubscription
        var timeout: Int?
        switch run {
        case .exclusion:
            subscription = .removeNode(entryId: entryId)
            timeout = exclusionTimeout
        case .removal:
            guard let deviceId else {
                return
            }
            subscription = .removeFailedNode(deviceId: deviceId)
        }
        let events = host.integrationsEvents(.zwaveJS(subscription))
        var isOver = false
        await withTaskGroup(of: Bool.self) { group in
            group.addTask { @MainActor in
                for await message in events {
                    guard !handle(message) else {
                        return true
                    }
                }
                return false
            }
            if let timeout {
                group.addTask {
                    try? await Task.sleep(for: .seconds(timeout))
                    return false
                }
            }
            isOver = await group.next() ?? false
            group.cancelAll()
        }
        guard !isOver, !Task.isCancelled else {
            return
        }
        // The time is up, or the server closed the subscription without an end.
        if step == .exclusion {
            _ = await host.integrations(.zwaveJS(.stopExclusion(entryId: entryId)))
            step = .timeout
        } else if step == .remove {
            step = .failed
        }
    }

    /// `_handleMessage`. `true` once the subscription is to be closed.
    private func handle(_ message: HADashboardValue) -> Bool {
        switch message["event"]?.stringValue {
        case "exclusion failed":
            step = .failed
            return true
        case "exclusion stopped":
            step = .remove
        case "node removed":
            removedNodeId = message["node"]?["node_id"]?.intValue
            step = .finished
            return true
        default:
            break
        }
        return false
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        ZWaveJSRemoveNodeSheet(host: host, entryId: DashboardZWaveJSPreviewFixtures.entryId)
    }
    .environmentObject(host.context)
}
