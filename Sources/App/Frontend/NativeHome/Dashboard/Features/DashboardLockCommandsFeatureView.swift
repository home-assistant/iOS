import Shared
import SwiftUI

/// A lock's lock and unlock buttons: the app's side of the frontend's
/// `hui-lock-commands-card-feature`.
///
/// A lock that asks for a code is handed to its details, where the code can be typed.
struct DashboardLockCommandsFeatureView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable

    init(entity: DashboardEntityObservable) {
        self.entity = entity
    }

    var body: some View {
        let state = entity.entity
        let isUnavailable = state == nil || state?.state == "unavailable"
        let needsCode = (state?.attributes.dictionary["code_format"] as? String)?.isEmpty == false
        let strings = HADesignSystemEnvironment.current.strings
        func run(_ service: String) {
            if needsCode {
                context.perform(.moreInfo(entityId: entity.entityId))
            } else {
                context.callService(domain: "lock", service: service, entityId: entity.entityId)
            }
        }
        return HAControlButtonGroup(thickness: DashboardCardFeaturesView.height) {
            HAControlButton(
                icon: .lockIcon,
                label: strings.lock,
                isDisabled: isUnavailable || ["locked", "locking"].contains(state?.state),
                size: nil
            ) {
                run("lock")
            }
            HAControlButton(
                icon: .lockOpenVariantIcon,
                label: strings.unlock,
                isDisabled: isUnavailable || ["unlocked", "unlocking", "open", "opening"].contains(state?.state),
                size: nil
            ) {
                run("unlock")
            }
        }
    }
}

#Preview {
    DashboardLockCommandsFeatureView(
        entity: DashboardPreviewFixtures.context.states.observable(for: "lock.front_door")
    )
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
