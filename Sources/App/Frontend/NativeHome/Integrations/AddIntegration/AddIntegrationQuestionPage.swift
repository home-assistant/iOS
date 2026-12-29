import HADashboardPanelsKit
import Shared
import SwiftUI

/// What the frontend says or asks before it adds an integration a link leads to: a page of its own,
/// as there is no row it could be asked from.
struct AddIntegrationQuestionPage: View {
    let question: AddIntegrationQuestion
    let isPushed: Bool
    let onConfirm: () async -> Void

    var body: some View {
        // At large text sizes it is taller than the screen.
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                Text(question.title)
                    .haFont(.title2)
                    .accessibilityAddTraits(.isHeader)
                if let text = question.text {
                    Text(text)
                        .haTextStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(DesignSystem.Spaces.two)
        }
        .dashboardBottomButtons {
            if let confirm = question.confirm {
                Button {
                    Task { await onConfirm() }
                } label: {
                    Text(confirm)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.primaryButton)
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

#Preview {
    NavigationStack {
        AddIntegrationQuestionPage(
            question: .protocolMissing(.zwaveJS, brand: nil),
            isPushed: false,
            onConfirm: {}
        )
    }
}
