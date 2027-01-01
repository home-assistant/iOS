import SwiftUI

/// What an entity can be added to: a new automation or script, for an administrator, and what the
/// app itself offers (a widget, a watch, a car screen). The app's side of the frontend's
/// `ha-more-info-add-to`.
///
/// Starting an automation or a script opens the server's editor, which has no native version
/// yet: the tap says so, like any other page the app does not draw.
struct DashboardMoreInfoAddToScreen: View {
    @EnvironmentObject private var context: DashboardContext
    @State private var appActions: [DashboardAddToAction]?

    let entityId: String

    var body: some View {
        let elements = context.hass.user?.isAdmin == true ? DashboardAddToElement.allCases : []
        ScrollView {
            if let appActions {
                if elements.isEmpty, appActions.isEmpty {
                    HAAlertView(context.strings.addToNoActions)
                        .padding(DesignSystem.Spaces.three)
                } else {
                    VStack(spacing: DesignSystem.Spaces.three) {
                        section(context.strings.addToAutomations, elements: elements.filter { !$0.isScript })
                        section(context.strings.addToScripts, elements: elements.filter(\.isScript))
                        if !appActions.isEmpty {
                            HAGroupedList(header: context.strings.addToAppActions) {
                                ForEach(appActions) { action in
                                    HAListItemButton(
                                        headline: action.name,
                                        supportingText: action.details,
                                        icon: MaterialDesignIcons(
                                            serversideValueNamed: action.icon,
                                            fallback: .plusBoxMultipleOutlineIcon
                                        ),
                                        endIcon: .plusIcon,
                                        isDisabled: !action.isEnabled
                                    ) {
                                        context.performAddToAction(action, entityId)
                                    }
                                }
                            }
                        }
                    }
                    .padding(DesignSystem.Spaces.three)
                }
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .padding(DesignSystem.Spaces.eight)
            }
        }
        .haThemedText()
        .haDialogSurface()
        .haThemedNavigationTitle()
        .navigationTitle(context.strings.moreInfoAddTo)
        .navigationBarTitleDisplayMode(.inline)
        .task(id: entityId) {
            let start = ContinuousClock.now
            let actions = await context.loadAddToActions(entityId)
            await DashboardPushTransition.settle(since: start)
            appActions = actions
        }
    }

    @ViewBuilder
    private func section(_ header: String, elements: [DashboardAddToElement]) -> some View {
        if !elements.isEmpty {
            HAGroupedList(header: header) {
                ForEach(elements, id: \.self) { element in
                    HAListItemButton(
                        headline: context.strings.addToElement(element),
                        icon: element.icon,
                        endIcon: .plusIcon
                    ) {
                        context.perform(.navigate(path: element.path(forEntityId: entityId)))
                    }
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        DashboardMoreInfoAddToScreen(entityId: "light.ceiling")
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
