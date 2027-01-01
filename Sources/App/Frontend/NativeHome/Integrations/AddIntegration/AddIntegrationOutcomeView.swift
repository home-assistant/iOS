import HADashboardPanelsKit
import Shared
import SwiftUI

/// What a pick led to as a page of its own, where there is no row to ask from: a question, over which
/// going on with it pushes what it opens, or why the server could not be asked.
struct AddIntegrationOutcomeView<Host: DashboardIntegrationsHost>: View {
    @Environment(\.openURL) private var openURL
    @ObservedObject private var host: Host
    @ObservedObject private var model: AddIntegrationModel
    /// What going on with the question opened.
    @State private var next: AddIntegrationDestination?
    /// Why the server could not be asked when the user went on.
    @State private var error: String?
    private let outcome: AddIntegrationOutcome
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
        self.outcome = outcome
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
                switch await model.goOn(with: question) {
                case let .open(.documentation(url)): openURL(url)
                case let .open(destination): next = destination
                case let .ask(question): next = .question(question)
                case let .failed(message): error = message ?? L10n.NativeHome.Flow.failed
                }
            }
            .addIntegrationDestination($next, host: host, model: model, onFinish: onFinish)
            .integrationError($error)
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
