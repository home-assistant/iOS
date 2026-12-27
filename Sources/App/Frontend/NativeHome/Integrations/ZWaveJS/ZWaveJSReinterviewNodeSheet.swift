import HADashboardPanelsKit
import SwiftUI

/// The dialog that interviews a Z-Wave device again (`dialog-zwave_js-reinterview-node`), in a
/// sheet with a navigation stack of its own: what it is for and the warning about battery-powered
/// devices, the button that starts it, then how far it is over its subscription (a share where
/// the server gives one, the stages it completed otherwise; it goes on when the sheet is left),
/// and whether it completed or failed.
struct ZWaveJSReinterviewNodeSheet<Host: DashboardIntegrationsHost>: View {
    private enum Status {
        case idle
        case started
        case failed
        case finished
    }

    @Environment(\.dashboardIntegrationsStrings) private var integrationsStrings
    @ObservedObject private var host: Host
    private let deviceId: String
    @State private var status = Status.idle
    @State private var run = 0
    @State private var progress: Double?
    @State private var stages: [String] = []

    init(host: Host, deviceId: String) {
        self.host = host
        self.deviceId = deviceId
    }

    private var strings: DashboardZWaveJSStrings {
        integrationsStrings.zwaveJS
    }

    var body: some View {
        IntegrationPageScroll {
            switch status {
            case .idle:
                Text(strings.reinterviewNodeIntroduction)
                Text(strings.reinterviewNodeBatteryDeviceWarning)
                    .italic()
            case .started:
                HAProgressBar(value: progress.map { $0 / 100 }, label: strings.reinterviewNodeInProgress)
                Text(strings.reinterviewNodeInProgress)
                    .bold()
                Text(strings.reinterviewNodeRunInBackground)
            case .failed:
                HAAlertView(strings.reinterviewNodeInterviewFailed, alertType: .error)
            case .finished:
                HAAlertView(strings.reinterviewNodeInterviewComplete, alertType: .success)
            }
            if progress == nil, !stages.isEmpty {
                HAGroupedList {
                    ForEach(Array(stages.enumerated()), id: \.offset) { _, stage in
                        HAListItemValue(label: stage) {
                            MaterialDesignIconsImage(icon: .checkCircleIcon, size: 20)
                                .foregroundStyle(Color.haSuccessColor)
                        }
                    }
                }
            }
        }
        .dashboardBottomButtons {
            if status == .idle {
                Button {
                    status = .started
                    run += 1
                } label: {
                    Text(strings.reinterviewNodeStartReinterview)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.primaryButton)
            }
        }
        .navigationTitle(strings.reinterviewNodeTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                CloseButton()
            }
        }
        .task(id: run) {
            guard run > 0 else {
                return
            }
            for await message in host.integrationsEvents(.zwaveJS(.refreshNodeInfo(deviceId: deviceId))) {
                guard !handle(message) else {
                    return
                }
            }
            // Closed by the server without saying how the interview ended.
            if status == .started, !Task.isCancelled {
                status = .failed
            }
        }
    }

    /// `_handleMessage`. `true` once the subscription is to be closed.
    private func handle(_ message: HADashboardValue) -> Bool {
        switch message["event"]?.stringValue {
        case "interview started":
            status = .started
        case "interview progress":
            status = .started
            progress = message["progress"]?.doubleValue
        case "interview stage completed":
            // The stages are the older servers' way: one that reports a share needs none.
            if progress == nil, let stage = message["stage"]?.stringValue {
                stages.append(stage)
            }
        case "interview failed":
            status = .failed
            return true
        case "interview completed":
            status = .finished
            return true
        default:
            break
        }
        return false
    }
}

#Preview {
    NavigationStack {
        ZWaveJSReinterviewNodeSheet(host: DashboardIntegrationsPreviewFixtures.host(), deviceId: "zwave-5")
    }
}
