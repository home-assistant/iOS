import Foundation
import HADashboardPanelsKit
@testable import HomeAssistant
import SwiftUI

/// "Add integration" in the states the snapshot tests draw it, on the fixture host.
enum AddIntegrationSnapshotPage: String, CaseIterable {
    case list
    case brand
    case discovered
    case question
    /// The same at the largest text size, where it scrolls under its button.
    case largeQuestion = "large-question"
    /// A device of an integration with discovered ones, asked for by another page.
    case integration

    @MainActor
    @ViewBuilder
    func view() -> some View {
        let host = DashboardIntegrationsPreviewFixtures.host()
        NavigationStack {
            switch self {
            case .list:
                AddIntegrationPage(host: host)
            case .brand:
                AddIntegrationBrandPage(
                    host: host,
                    model: AddIntegrationModel(host: host),
                    integration: IntegrationDescription(
                        domain: "philips",
                        name: "Philips",
                        integrations: [
                            IntegrationDescription(domain: "hue", name: "Philips Hue", hasConfigFlow: true),
                            IntegrationDescription(domain: "dynalite", name: "Philips Dynalite", isCloud: true),
                        ],
                        iotStandards: ["zigbee", "matter"]
                    ),
                    onFinish: { _ in }
                )
            case .discovered:
                AddIntegrationPage(host: host, start: .brand("_discovered"))
            case .integration:
                AddIntegrationPage(host: host, start: .device(domain: "hue"))
            case .question, .largeQuestion:
                AddIntegrationQuestionPage(
                    question: .protocolMissing(.zwaveJS, brand: nil),
                    isPushed: false,
                    onConfirm: {}
                )
            }
        }
        .environmentObject(host.context)
        .environment(\.dynamicTypeSize, self == .largeQuestion ? .accessibility5 : .large)
    }
}
