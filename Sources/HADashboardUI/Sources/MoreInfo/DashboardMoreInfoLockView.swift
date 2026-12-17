import HAKit
import SwiftUI

/// The details of a lock: one large switch between locked and unlocked. The app's side of the
/// frontend's `more-info-lock`.
///
/// A lock that asks for a code cannot be worked from here yet: the keypad has no native
/// version, which is said rather than sending the lock a command it would refuse.
struct DashboardMoreInfoLockView: View {
    @EnvironmentObject private var context: DashboardContext

    let entity: HAEntity
    let now: Date

    /// `LockEntityFeature.OPEN`.
    private static let openFeature = 1

    var body: some View {
        let attributes = DashboardEntityAttributes(entity)
        let needsCode = attributes.string("code_format")?.isEmpty == false
        let call: (Service) -> Void = { service in
            if needsCode {
                context.perform(.unavailable(.lockCode))
            } else {
                context.callService(domain: .lock, service: service, entityId: entity.entityId)
            }
        }
        HAMoreInfoLock(
            state: context.presenter.stateText(entity),
            lastChanged: entity.lastChanged,
            now: now,
            isLocked: Binding(
                get: { Domain.State.locked.contains(state: entity.state) },
                set: { call($0 ? .lock : .unlock) }
            ),
            color: context.presenter.color(entity: entity),
            isUnknown: entity.state == "unknown",
            isJammed: entity.state == "jammed",
            isUnavailable: entity.state == "unavailable",
            canOpen: attributes.supports(Self.openFeature),
            onOpen: attributes.supports(Self.openFeature) ? { call(.open) } : nil
        )
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.context.states.entity("lock.front_door") {
        DashboardMoreInfoLockView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
