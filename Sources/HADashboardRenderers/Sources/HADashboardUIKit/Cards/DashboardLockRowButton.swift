import HAKit
import SwiftUI

/// The button at the end of a lock's row: the frontend's `hui-lock-entity-row`. A lock that asks
/// for a code opens its details, where the code is typed.
struct DashboardLockRowButton: View {
    @EnvironmentObject private var context: DashboardContext

    let entity: HAEntity
    let confirmation: HADashboardActionConfirmation?

    var body: some View {
        let strings = HADesignSystemEnvironment.current.strings
        Button(isLocked ? strings.unlock : strings.lock) {
            context.run(action, entityId: entity.entityId)
        }
        .buttonStyle(.haCompact(.brand, appearance: .plain, size: .small))
        .disabled(entity.state == Domain.State.unavailable.rawValue)
        .padding(.trailing, -DesignSystem.Spaces.one)
    }

    private var isLocked: Bool {
        entity.state == Domain.State.locked.rawValue
    }

    private var action: HADashboardAction {
        guard DashboardEntityAttributes(entity).string("code_format")?.isEmpty != false else {
            return .moreInfo(entityId: entity.entityId)
        }
        let call = HADashboardServiceCall(
            domain: Domain.lock.rawValue,
            service: (isLocked ? Service.unlock : Service.lock).rawValue,
            target: ["entity_id": .string(entity.entityId)],
            data: nil
        )
        return confirmation.map { .confirmed(.performAction(call), $0) } ?? .performAction(call)
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.context.states.entity("lock.front_door") {
        DashboardLockRowButton(entity: entity, confirmation: nil)
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
