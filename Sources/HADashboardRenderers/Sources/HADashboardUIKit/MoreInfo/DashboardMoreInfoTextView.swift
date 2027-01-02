import HAKit
import SwiftUI

/// The details of a text the user sets: the entity's badge beside a field holding it. The app's
/// side of the frontend's `state-card-text` and `state-card-input_text`.
struct DashboardMoreInfoTextView: View {
    @EnvironmentObject private var context: DashboardContext
    @State private var text = ""

    let entity: HAEntity

    var body: some View {
        let presenter = context.presenter
        HAMoreInfoText(
            name: presenter.name(entityId: entity.entityId, entity: entity),
            icon: presenter.icon(entityId: entity.entityId, entity: entity),
            text: $text,
            isPassword: DashboardEntityAttributes(entity).string("mode") == "password",
            isUnavailable: entity.state == Domain.State.unavailable.rawValue,
            onSubmit: {
                guard text != entity.state else { return }
                context.callService(
                    domain: Domain(rawValue: entity.domain) ?? .text,
                    service: .setValue,
                    entityId: entity.entityId,
                    data: ["value": .string(text)]
                )
            }
        )
        .onAppear { text = entity.state }
        .onChange(of: entity.state) { text = $0 }
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.entity("text.greeting", "Hello world", ["friendly_name": "Greeting"]) {
        DashboardMoreInfoTextView(entity: entity)
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
