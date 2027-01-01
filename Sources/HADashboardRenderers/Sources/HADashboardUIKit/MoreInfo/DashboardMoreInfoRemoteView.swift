import HAKit
import SwiftUI

/// A remote's details: its row with its switch, and the activity it is on where it has any. The
/// app's side of the frontend's `more-info-remote`.
struct DashboardMoreInfoRemoteView: View {
    @EnvironmentObject private var context: DashboardContext

    let entity: HAEntity
    let now: Date

    /// `RemoteEntityFeature.ACTIVITY`.
    private static let activityFeature = 4

    var body: some View {
        let attributes = DashboardEntityAttributes(entity)
        let activities = attributes.strings("activity_list")
        VStack(spacing: DesignSystem.Spaces.two) {
            DashboardMoreInfoStateView(entity: entity, now: now)
            if attributes.supportedFeatures & Self.activityFeature != 0 {
                HASelect(
                    label: context.strings.remoteActivity,
                    options: activities.map {
                        HASelectOption(
                            id: $0,
                            title: context.presenter.attributeText("activity", of: entity, value: $0)
                        )
                    },
                    selection: Binding(
                        get: { attributes.string("current_activity") ?? "" },
                        set: { activity in
                            guard !activity.isEmpty, activity != attributes.string("current_activity") else {
                                return
                            }
                            context.callService(
                                domain: .remote,
                                service: .turnOn,
                                entityId: entity.entityId,
                                data: ["activity": .string(activity)]
                            )
                        }
                    )
                )
            }
        }
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.entity("remote.tv", "on", [
        "supported_features": 4, "activity_list": ["Watch TV", "Listen to music"], "current_activity": "Watch TV",
    ]) {
        DashboardMoreInfoRemoteView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
