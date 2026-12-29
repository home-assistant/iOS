import HADashboardPanelsKit
import Shared
import SwiftUI

/// "Add integration" (`dialog-add-integration`): the list of what can be added, or what it opens on
/// when a page or a link asks for one integration, by the frontend's rules.
///
/// It is shown in a navigation stack of its own, in a sheet, or pushed on one. `onFinish` is told
/// how a flow it ran ended; the page closes with one that is done, as the frontend's dialog does.
struct AddIntegrationPage<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    @StateObject private var model: AddIntegrationModel
    /// What the page opens on, once the server has said what there is; `nil` for the list.
    @State private var opening: AddIntegrationOutcome?
    @State private var isReady = false
    private let start: DashboardAddIntegrationStart
    private let isPushed: Bool
    private let onFinish: (DataEntryFlowStep?) -> Void

    /// - Parameter isPushed: Whether the page is pushed on a stack, whose back button then leaves
    ///   it.
    init(
        host: Host,
        start: DashboardAddIntegrationStart = .all,
        isPushed: Bool = false,
        onFinish: @escaping (DataEntryFlowStep?) -> Void = { _ in }
    ) {
        self.host = host
        _model = StateObject(wrappedValue: AddIntegrationModel(host: host))
        self.start = start
        self.isPushed = isPushed
        self.onFinish = onFinish
    }

    var body: some View {
        Group {
            if isReady, let opening {
                AddIntegrationOutcomeView(
                    host: host,
                    model: model,
                    outcome: opening,
                    isPushed: isPushed,
                    onFinish: finish
                )
            } else {
                Group {
                    if isReady, let descriptions = model.descriptions {
                        AddIntegrationList(
                            host: host,
                            model: model,
                            descriptions: descriptions,
                            onFinish: finish
                        )
                    } else if isReady {
                        HAEmptyStateView(
                            icon: .alertCircleOutlineIcon,
                            description: L10n.NativeHome.Flow.failed
                        ) {}
                    } else {
                        ProgressView()
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
                .navigationTitle(FrontendStrings.uiPanelConfigIntegrationsAddIntegration)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    if !isPushed {
                        ToolbarItem(placement: .cancellationAction) {
                            CloseButton()
                        }
                    }
                }
            }
        }
        .task {
            guard !isReady else {
                return
            }
            await model.load()
            opening = await model.opening(start)
            isReady = true
        }
    }

    /// A flow the page ran was closed: the page goes with one that is done.
    private func finish(_ ended: DataEntryFlowStep?) {
        onFinish(ended)
        if ended != nil {
            dismiss()
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        AddIntegrationPage(host: host)
    }
    .environmentObject(host.context)
}
