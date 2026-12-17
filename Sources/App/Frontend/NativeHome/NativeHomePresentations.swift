import Shared
import SwiftUI

/// What a tap on a native dashboard presents over it: an entity's details, the server's
/// notifications, Assist, the question an action asks before it runs, and the alert for what has
/// no native version yet.
///
/// A sheet presents from the screen on top. The pages and the sheet over them both carry this
/// modifier, and each only answers while it is the one on top.
struct NativeHomePresentations: ViewModifier {
    @ObservedObject var viewModel: NativeHomeViewModel
    let transitionNamespace: Namespace.ID
    /// Whether this is the sheet's copy, which answers while a sheet is up.
    let isInSheet: Bool

    private var isOnTop: Bool {
        (viewModel.router.areaSheet != nil) == isInSheet
    }

    func body(content: Content) -> some View {
        content
            // An entity's details, out of the card or badge that was tapped.
            .sheet(item: Binding(
                get: { isOnTop ? viewModel.router.moreInfo : nil },
                set: { viewModel.router.moreInfo = $0 }
            )) { target in
                DashboardMoreInfoView(
                    entity: viewModel.context.states.observable(for: target.entityId),
                    onClose: { viewModel.router.moreInfo = nil }
                )
                // What the details ask for and cannot have is said over the details.
                .modifier(NativeHomeAlerts(router: viewModel.router, context: viewModel.context, isActive: true))
                .environmentObject(viewModel.context)
                .presentationDetents(DashboardMoreInfoView.detents(forEntityId: target.entityId))
                .modify { view in
                    if #available(iOS 18.0, *), let sourceID = target.sourceID {
                        view.navigationTransition(.zoom(sourceID: sourceID, in: transitionNamespace))
                    } else {
                        view
                    }
                }
            }
            // Assist, which is a screen of the app's own.
            .fullScreenCover(item: Binding(
                get: { isOnTop ? viewModel.router.assist : nil },
                set: { viewModel.router.assist = $0 }
            )) { request in
                AssistView.build(
                    server: viewModel.server,
                    preferredPipelineId: request.pipelineId,
                    autoStartRecording: request.startsListening
                ) {
                    viewModel.router.assist = nil
                }
            }
            // The server's notifications, where the frontend has a panel beside its sidebar.
            .sheet(isPresented: Binding(
                get: { isOnTop && viewModel.router.isShowingNotifications },
                set: { viewModel.router.isShowingNotifications = $0 }
            )) {
                NativeHomeNotificationsView(viewModel: viewModel)
            }
            // The alerts, unless an entity's details are up: an alert is said from whatever is
            // on top, and the details carry their own.
            .modifier(NativeHomeAlerts(
                router: viewModel.router,
                context: viewModel.context,
                isActive: isOnTop
                    && viewModel.router.moreInfo == nil
            ))
    }
}

#Preview {
    Color.clear
        .modifier(NativeHomePresentations(
            viewModel: NativeHomeViewModel(server: ServerFixture.standard),
            transitionNamespace: Namespace().wrappedValue,
            isInSheet: false
        ))
}
