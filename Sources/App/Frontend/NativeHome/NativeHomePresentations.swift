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
            // What an action asks before it runs, when its configuration says to ask.
            .alert(
                viewModel.router.confirmation?.confirmation.title ?? "",
                isPresented: Binding(
                    get: { isOnTop && viewModel.router.confirmation != nil },
                    set: { isPresented in
                        if !isPresented {
                            viewModel.router.confirmation = nil
                        }
                    }
                ),
                presenting: viewModel.router.confirmation
            ) { request in
                Button(request.confirmation.dismissText ?? L10n.cancelLabel, role: .cancel) {}
                Button(request.confirmation.confirmText ?? L10n.okLabel) {
                    viewModel.context.confirm(request)
                }
            } message: { request in
                Text(viewModel.context.confirmationText(for: request))
            }
            // What was asked for and has no native version yet is said, not swapped for
            // something else.
            .alert(
                L10n.NativeHome.Unsupported.title,
                isPresented: Binding(
                    get: { isOnTop && viewModel.router.unsupportedAction != nil },
                    set: { isPresented in
                        if !isPresented {
                            viewModel.router.unsupportedAction = nil
                        }
                    }
                ),
                presenting: viewModel.router.unsupportedAction
            ) { _ in
                Button(L10n.okLabel, role: .cancel) {}
            } message: { action in
                Text(action.message)
            }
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
