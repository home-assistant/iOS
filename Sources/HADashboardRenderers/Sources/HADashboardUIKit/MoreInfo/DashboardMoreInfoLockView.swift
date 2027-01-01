import HAKit
import SwiftUI

/// The details of a lock: one large switch between locked and unlocked. The app's side of the
/// frontend's `more-info-lock`.
///
/// A lock that asks for a code asks for it before each command, in an alert of the system's, as
/// an alarm's details do: the frontend's `showEnterCodeDialog`, with a number pad for a code of
/// digits.
struct DashboardMoreInfoLockView: View {
    @EnvironmentObject private var context: DashboardContext
    /// The command waiting for the code to be typed.
    @State private var pendingService: Service?
    @State private var code = ""

    let entity: HAEntity
    let now: Date

    /// `LockEntityFeature.OPEN`.
    private static let openFeature = 1

    var body: some View {
        let attributes = DashboardEntityAttributes(entity)
        let needsCode = attributes.string("code_format")?.isEmpty == false
        let call: (Service) -> Void = { service in
            if needsCode {
                code = ""
                pendingService = service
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
            // `canOpen`: not while it is open or on its way somewhere, unless its state is a guess.
            canOpen: attributes.supports(Self.openFeature) && (
                attributes.bool("assumed_state") == true
                    || ![Domain.State.open, .opening, .unlocking, .locking].map(\.rawValue).contains(entity.state)
            ),
            onOpen: attributes.supports(Self.openFeature) ? { call(.open) } : nil
        )
        .alert(
            context.strings.alarmEnterCode,
            isPresented: Binding(get: { pendingService != nil }, set: { isPresented in
                if !isPresented {
                    pendingService = nil
                }
            })
        ) {
            SecureField(context.strings.alarmCode, text: $code)
                .keyboardType(attributes.string("code_format") == "^\\d+$" ? .numberPad : .default)
            Button(context.strings.cancel, role: .cancel) {
                code = ""
            }
            Button(context.strings.ok) {
                if let pendingService {
                    context.callService(
                        domain: .lock,
                        service: pendingService,
                        entityId: entity.entityId,
                        data: ["code": .string(code)]
                    )
                }
                code = ""
            }
        }
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.context.states.entity("lock.front_door") {
        DashboardMoreInfoLockView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
