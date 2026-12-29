import HADashboardPanelsKit
import SwiftUI

/// What the Matter device dialogs that do one thing share (ping, re-interview): what the thing is
/// and the warning about battery-powered devices, the button that starts it, then a bar while it
/// runs, and how it ended. Drawn in a sheet with a navigation stack of its own.
struct MatterTaskSheetLayout<Result: View>: View {
    let title: String
    let introduction: String
    let warning: String
    let start: String
    let inProgress: String
    var background: String?
    let failed: String
    let status: MatterTaskStatus
    let onStart: () -> Void
    @ViewBuilder let result: Result

    var body: some View {
        IntegrationPageScroll {
            switch status {
            case .idle:
                Text(introduction)
                Text(warning)
                    .italic()
            case .started:
                HAProgressBar(label: inProgress)
                Text(inProgress)
                    .bold()
                if let background {
                    Text(background)
                }
            case .failed:
                HAAlertView(failed, alertType: .error)
            case .finished:
                result
            }
        }
        .dashboardBottomButtons {
            if status == .idle {
                Button(action: onStart) {
                    Text(start)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.primaryButton)
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                CloseButton()
            }
        }
    }
}

#Preview {
    NavigationStack {
        MatterTaskSheetLayout(
            title: "Ping device",
            introduction: "Perform a ping request on your Matter device.",
            warning: "Battery-powered devices need to be awake.",
            start: "Start ping",
            inProgress: "Pinging…",
            failed: "The ping failed",
            status: .idle,
            onStart: {}
        ) {
            EmptyView()
        }
    }
}
