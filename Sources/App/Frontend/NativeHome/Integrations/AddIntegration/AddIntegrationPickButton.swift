import HADashboardPanelsKit
import Shared
import SwiftUI

/// A row of "Add integration" that asks the server what picking it leads to: it opens that, or
/// asks first what the frontend asks, from the row itself.
struct AddIntegrationPickButton<Label: View>: View {
    @Environment(\.openURL) private var openURL
    @ObservedObject var model: AddIntegrationModel
    @Binding var destination: AddIntegrationDestination?
    let pick: () async -> AddIntegrationOutcome
    @ViewBuilder let label: Label
    @State private var question: AddIntegrationQuestion?
    @State private var isAsking = false
    @State private var error: String?
    /// A second tap waits for the first one's answer.
    @State private var isPicking = false

    var body: some View {
        Button {
            guard !isPicking else {
                return
            }
            isPicking = true
            Task {
                await show(pick())
                isPicking = false
            }
        } label: {
            label
                .contentShape(Rectangle())
        }
        .haTextStyle(.primary)
        .alert(
            question?.title ?? "",
            isPresented: $isAsking,
            presenting: question
        ) { asked in
            if let confirm = asked.confirm {
                Button(confirm) {
                    Task {
                        await goOn(from: asked)
                    }
                }
            }
            Button(L10n.cancelLabel, role: .cancel) {}
        } message: { asked in
            if let text = asked.text {
                Text(text)
            }
        }
        .integrationError($error)
    }

    /// A question that leads to another has it on a page: an alert is lost while the one before it goes.
    private func goOn(from asked: AddIntegrationQuestion) async {
        let outcome = await model.goOn(with: asked)
        if case let .ask(next) = outcome {
            destination = .question(next)
        } else {
            show(outcome)
        }
    }

    private func show(_ outcome: AddIntegrationOutcome) {
        switch outcome {
        case let .open(.documentation(url)): openURL(url)
        case let .open(opened): destination = opened
        case let .ask(asked):
            question = asked
            isAsking = true
        case let .failed(message): error = message ?? L10n.NativeHome.Flow.failed
        }
    }
}

#Preview {
    List {
        AddIntegrationPickButton(
            model: AddIntegrationModel(host: DashboardIntegrationsPreviewFixtures.host()),
            destination: .constant(nil),
            pick: { .ask(.protocolMissing(.zha, brand: "IKEA")) },
            label: { AddIntegrationRow(domain: "zha", title: "Zigbee", accessory: .page) }
        )
    }
}
