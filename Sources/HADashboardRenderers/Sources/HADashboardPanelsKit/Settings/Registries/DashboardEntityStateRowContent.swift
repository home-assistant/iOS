import HADashboardUIKit
import SwiftUI

/// What ``DashboardEntityStateRow`` draws, observing the one entity it is about: a row of a page
/// that is not drawn again when states change still says the state its entity is in.
struct DashboardEntityStateRowContent: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject var entity: DashboardEntityObservable
    /// The name to give it when it has no state to take one from.
    var fallbackName: String?

    var body: some View {
        let entityId = entity.entityId
        let state = entity.entity
        Button {
            context.perform(.moreInfo(entityId: entityId))
        } label: {
            DashboardConfigRow(
                title: state
                    .map { context.presenter.name(entityId: entityId, entity: $0) } ?? fallbackName ?? entityId,
                isDimmed: state == nil
            ) {
                DashboardConfigIcon(icon: context.presenter.icon(entityId: entityId, entity: state))
            } trailing: {
                if let state {
                    Text(context.presenter.stateText(state))
                        .haTextStyle(.secondary)
                        .lineLimit(1)
                }
            }
        }
        .haTextTint()
        .haThemedFont()
    }
}

#Preview {
    List {
        DashboardEntityStateRowContent(
            entity: DashboardConfigPreviewFixtures.context.states.observable(for: "light.ceiling")
        )
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
