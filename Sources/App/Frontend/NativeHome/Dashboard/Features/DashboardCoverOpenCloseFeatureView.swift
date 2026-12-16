import Shared
import SwiftUI

/// A cover's open, stop and close buttons: the app's side of the frontend's
/// `hui-cover-open-close-card-feature`.
struct DashboardCoverOpenCloseFeatureView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable

    init(entity: DashboardEntityObservable) {
        self.entity = entity
    }

    /// The bits of `CoverEntityFeature` the buttons depend on.
    private enum Feature {
        static let open = 1
        static let close = 2
        static let stop = 8
    }

    var body: some View {
        let state = entity.entity
        let attributes = state?.attributes.dictionary ?? [:]
        let features = (attributes["supported_features"] as? NSNumber)?.intValue ?? 0
        let position = (attributes["current_position"] as? NSNumber)?.intValue
        let isUnavailable = state == nil || state?.state == "unavailable"
        // An assumed state means the cover cannot tell where it is, so every button stays live.
        let isAssumed = attributes["assumed_state"] as? Bool == true
        let isFullyOpen = position.map { $0 == 100 } ?? (state?.state == "open")
        let isFullyClosed = position.map { $0 == 0 } ?? (state?.state == "closed")
        // What opens sideways has arrows that say so: the frontend's `computeOpenIcon`.
        let isHorizontal = ["awning", "door", "gate", "curtain"].contains(attributes["device_class"] as? String)
        HAControlButtonGroup(thickness: DashboardCardFeaturesView.height) {
            if features & Feature.open != 0 {
                HAControlButton(
                    icon: isHorizontal ? .arrowExpandHorizontalIcon : .arrowUpIcon,
                    label: L10n.NativeHome.Cover.open,
                    isDisabled: isUnavailable || (!isAssumed && (isFullyOpen || state?.state == "opening")),
                    size: nil
                ) {
                    context.callService(domain: "cover", service: "open_cover", entityId: entity.entityId)
                }
            }
            if features & Feature.stop != 0 {
                HAControlButton(
                    icon: .stopIcon,
                    label: L10n.NativeHome.Cover.stop,
                    isDisabled: isUnavailable,
                    size: nil
                ) {
                    context.callService(domain: "cover", service: "stop_cover", entityId: entity.entityId)
                }
            }
            if features & Feature.close != 0 {
                HAControlButton(
                    icon: isHorizontal ? .arrowCollapseHorizontalIcon : .arrowDownIcon,
                    label: L10n.NativeHome.Cover.close,
                    isDisabled: isUnavailable || (!isAssumed && (isFullyClosed || state?.state == "closing")),
                    size: nil
                ) {
                    context.callService(domain: "cover", service: "close_cover", entityId: entity.entityId)
                }
            }
        }
    }
}

#Preview {
    DashboardCoverOpenCloseFeatureView(
        entity: DashboardPreviewFixtures.context.states.observable(for: "cover.blinds")
    )
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
