import HADashboardPanelsKit
import Shared
import SwiftUI

/// What a pick led to as a page of its own, where there is no row to ask from: a question, what going
/// on with it opens, in its place, or why the server could not be asked.
struct AddIntegrationOutcomeView<Host: DashboardIntegrationsHost>: View {
    @Environment(\.openURL) private var openURL
    @ObservedObject private var host: Host
    @ObservedObject private var model: AddIntegrationModel
    @State private var outcome: AddIntegrationOutcome
    private let isPushed: Bool
    private let onFinish: (DataEntryFlowStep?) -> Void

    init(
        host: Host,
        model: AddIntegrationModel,
        outcome: AddIntegrationOutcome,
        isPushed: Bool,
        onFinish: @escaping (DataEntryFlowStep?) -> Void
    ) {
        self.host = host
        self.model = model
        _outcome = State(initialValue: outcome)
        self.isPushed = isPushed
        self.onFinish = onFinish
    }

    var body: some View {
        switch outcome {
        case let .open(destination):
            AddIntegrationDestinationView(
                host: host,
                model: model,
                destination: destination,
                isPushed: isPushed,
                onFinish: onFinish
            )
        case let .ask(question):
            AddIntegrationQuestionPage(question: question, isPushed: isPushed) {
                let next = await model.goOn(with: question)
                if case let .open(.documentation(url)) = next {
                    openURL(url)
                } else {
                    outcome = next
                }
            }
        case let .failed(message):
            HAEmptyStateView(
                icon: .alertCircleOutlineIcon,
                description: message ?? L10n.NativeHome.Flow.failed
            ) {}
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
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        AddIntegrationOutcomeView(
            host: host,
            model: AddIntegrationModel(host: host),
            outcome: .ask(.protocolMissing(.zha, brand: nil)),
            isPushed: false,
            onFinish: { _ in }
        )
    }
    .environmentObject(host.context)
}
