import SwiftUI

/// A lock's "Open door" button: the app's side of the frontend's
/// `hui-lock-open-door-card-feature`.
///
/// The first tap asks to be sure, in the warning colour; a second within five seconds opens the
/// door, and the feature says it is done for two. A lock that asks for a code is handed to its
/// details, where the code can be typed.
struct DashboardLockOpenDoorFeatureView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    @State private var step: LockOpenDoorStep = .normal

    init(entity: DashboardEntityObservable) {
        self.entity = entity
    }

    var body: some View {
        if let state = entity.entity, LockOpenDoorFeature.supports(state) {
            let strings = HADesignSystemEnvironment.current.strings
            Group {
                if step == .done {
                    Label {
                        Text(strings.openDoorDone)
                    } icon: {
                        MaterialDesignIconsImage(icon: .checkIcon, size: 20)
                    }
                    // `.open-done`: medium, in the success colour, centred where the button was.
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.haSuccessColor)
                    .frame(maxWidth: .infinity)
                    .frame(height: DashboardCardFeaturesView.height)
                } else {
                    HAControlButtonGroup(thickness: DashboardCardFeaturesView.height) {
                        HAControlButton(
                            title: step == .confirm ? strings.openDoorConfirm : strings.openDoor,
                            isDisabled: !LockOpenDoorFeature.canOpen(state),
                            tint: step == .confirm ? .haWarningColor : nil
                        ) {
                            let next = step.afterTap
                            if next.opens, LockOpenDoorFeature.needsCode(state) {
                                step = .normal
                                context.perform(.moreInfo(entityId: state.entityId))
                                return
                            }
                            if next.opens {
                                context.callService(domain: .lock, service: .open, entityId: state.entityId)
                            }
                            step = next.step
                        }
                    }
                }
            }
            .task(id: step) {
                guard let timeout = step.timeout else {
                    return
                }
                try? await Task.sleep(for: timeout)
                if !Task.isCancelled {
                    step = .normal
                }
            }
        }
    }
}

#Preview {
    DashboardLockOpenDoorFeatureView(
        entity: DashboardEntityObservable(
            entityId: "lock.front_door",
            entity: DashboardPreviewFixtures.entity("lock.front_door", "locked", ["supported_features": 1])
        )
    )
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
