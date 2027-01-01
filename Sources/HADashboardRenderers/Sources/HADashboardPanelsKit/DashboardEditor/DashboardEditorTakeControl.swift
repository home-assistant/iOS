import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// Editing a dashboard a strategy makes asks to take control of it first (`hui-dialog-save-config`):
/// what it draws now is worked out once, and is what is stored.
struct DashboardEditorTakeControl<Host: DashboardEditorHost>: View {
    @State private var isReady = false
    /// What the dashboard draws, `nil` when one of its strategies has no port here.
    @State private var generated: HADashboardValue?

    let host: Host
    let urlPath: String?
    /// The dashboard as it is stored, with its strategy.
    let configuration: HADashboardValue
    let generator: DashboardGenerator
    let strings: DashboardEditorStrings
    let onSaved: () -> Void

    var body: some View {
        Group {
            if isReady {
                DashboardTakeControlSheet(
                    host: host,
                    urlPath: urlPath,
                    generated: generated,
                    onlyEmptyNote: strings.takeControlOnlyEmpty,
                    dismissesOnSave: false,
                    onSaved: onSaved
                )
            } else {
                ProgressView()
            }
        }
        .task(id: configuration) {
            generated = generator.expandedConfiguration(configuration, context: host.context)
            isReady = true
        }
    }
}

#Preview {
    DashboardEditorTakeControl(
        host: DashboardPanelsPreviewHost(),
        urlPath: "my-home",
        configuration: ["strategy": ["type": "original-states"]],
        generator: DashboardGenerator(),
        strings: DashboardEditorStrings()
    ) {}
}
