import HADashboardUIKit
import SwiftUI

/// Taking control of a dashboard the server generates (`hui-dialog-save-config`), as a native
/// sheet: what it means, the choice to start from an empty dashboard, and the button that stores
/// the dashboard so it becomes the user's. A dashboard written in YAML is told how it is taken
/// over in its file instead. Editing what was stored is the dashboard editor's, which this does
/// not open.
public struct DashboardTakeControlSheet<Host: DashboardDashboardsHost>: View {
    @Environment(\.dashboardsStrings) private var allStrings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    @State private var startsEmpty: Bool
    @State private var isSaving = false
    @State private var error: String?

    private let urlPath: String?
    private let mode: DashboardConfigMode
    private let generated: HADashboardValue?
    private let onlyEmptyNote: String?
    private let dismissesOnSave: Bool
    private let onSaved: () -> Void

    /// - Parameters:
    ///   - urlPath: the dashboard's address, `nil` for the overview.
    ///   - mode: how the dashboard is kept.
    ///   - generated: the dashboard as it is drawn now, its strategies worked out
    ///     (`expandLovelaceConfigStrategies`), which is what is stored unless an empty one is asked
    ///     for. `nil` when the app cannot work it out: only an empty one is offered then.
    ///   - onlyEmptyNote: why only an empty dashboard is offered, for when `generated` is `nil`.
    ///   - dismissesOnSave: whether the sheet closes itself once the dashboard is stored.
    ///   - onSaved: the dashboard is the user's from now on.
    public init(
        host: Host,
        urlPath: String?,
        mode: DashboardConfigMode = .storage,
        generated: HADashboardValue?,
        onlyEmptyNote: String? = nil,
        dismissesOnSave: Bool = true,
        onSaved: @escaping () -> Void = {}
    ) {
        self.host = host
        self.urlPath = urlPath
        self.mode = mode
        self.generated = generated
        self.onlyEmptyNote = onlyEmptyNote
        self.dismissesOnSave = dismissesOnSave
        _startsEmpty = State(initialValue: generated == nil)
        self.onSaved = onSaved
    }

    private var strings: DashboardsManagementStrings {
        allStrings.management
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                    if let error {
                        HAAlertView(strings.takeControlFailed(error), alertType: .error)
                    }
                    Text(strings.takeControlParagraph)
                    if mode == .yaml {
                        Text(strings.takeControlYAMLMode)
                        Text(strings.takeControlYAMLControl)
                    } else {
                        Text(strings.takeControlSure)
                        if generated == nil, let onlyEmptyNote {
                            HAAlertView(onlyEmptyNote)
                        }
                        HASwitchField(
                            label: strings.takeControlEmpty,
                            isOn: $startsEmpty,
                            isDisabled: isSaving || generated == nil
                        )
                    }
                }
                .padding(DesignSystem.Spaces.two)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .dashboardBottomButtons {
                if mode != .yaml {
                    Button {
                        Task {
                            await save()
                        }
                    } label: {
                        Text(strings.takeControlSave)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.primaryButton)
                    .disabled(isSaving)
                }
            }
            .navigationTitle(strings.takeControlHeader)
            .navigationBarTitleDisplayMode(.inline)
            .interactiveDismissDisabled(startsEmpty && generated != nil)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    if mode == .yaml {
                        CloseButton()
                    } else {
                        Button(allStrings.common.cancel) {
                            dismiss()
                        }
                    }
                }
            }
        }
        .haSoftTopEdge()
    }

    private func save() async {
        isSaving = true
        defer { isSaving = false }
        let config = DashboardTakeControl.config(
            startsEmpty: startsEmpty || generated == nil,
            generated: generated ?? DashboardTakeControl.emptyConfig
        )
        switch await host.dashboards(.saveDashboardConfig(urlPath: urlPath, config: config)) {
        case .success:
            onSaved()
            if dismissesOnSave {
                dismiss()
            }
        case let .failure(failure):
            error = failure.message ?? allStrings.common.unknownError
        }
    }
}

#Preview {
    DashboardTakeControlSheet(host: DashboardPanelsPreviewHost(), urlPath: "map", generated: ["views": []])
}
