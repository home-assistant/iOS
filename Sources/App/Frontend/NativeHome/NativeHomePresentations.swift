import Shared
import SwiftUI

/// What a tap on a native dashboard presents over it: an entity's details, a page with no native
/// version, and the alert for something that cannot be done natively.
///
/// A sheet presents from the screen on top. The dashboard and the sheet over it both carry this
/// modifier, and each only answers while it is the one on top.
struct NativeHomePresentations: ViewModifier {
    @ObservedObject var viewModel: NativeHomeViewModel
    let transitionNamespace: Namespace.ID
    /// Whether this is the sheet's copy, which answers while a sheet is up.
    let isInSheet: Bool

    private var isOnTop: Bool {
        (viewModel.areaSheet != nil) == isInSheet
    }

    func body(content: Content) -> some View {
        content
            // An entity's details, out of the card or badge that was tapped.
            .sheet(item: Binding(
                get: { isOnTop ? viewModel.moreInfo : nil },
                set: { viewModel.moreInfo = $0 }
            )) { target in
                DashboardMoreInfoView(
                    entity: viewModel.context.states.observable(for: target.entityId),
                    onClose: { viewModel.moreInfo = nil },
                    onOpenFrontendDialog: { viewModel.showFrontendMoreInfo(entityId: target.entityId) }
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
            // A page with no native version, over the dashboard rather than in its place.
            .sheet(item: Binding(
                get: { isOnTop ? viewModel.webPage : nil },
                set: { viewModel.webPage = $0 }
            )) { page in
                NativeHomeWebSheet(
                    server: viewModel.server,
                    page: page,
                    transitionNamespace: transitionNamespace,
                    onNavigate: { viewModel.webPageDidNavigate(to: $0) }
                )
            }
            // What a tap asked for and the native view cannot do is said, not swapped for
            // something else.
            .alert(
                L10n.NativeHome.Unsupported.title,
                isPresented: Binding(
                    get: { isOnTop && viewModel.unsupportedAction != nil },
                    set: { isPresented in
                        if !isPresented {
                            viewModel.unsupportedAction = nil
                        }
                    }
                ),
                presenting: viewModel.unsupportedAction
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
